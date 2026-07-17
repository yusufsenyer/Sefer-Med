import { NextRequest, NextResponse } from "next/server";
import { extractTextFromBuffer } from "@/lib/ai/extract-text";
import { analyzeArticleText } from "@/lib/ai/groq-client";
import { AnalysisResultSchema } from "@/lib/ai/schema";

const MAX_FILE_SIZE = 20 * 1024 * 1024; // 20MB

const SUPPORTED_MIME_TYPES = [
  "application/pdf",
  "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
  "text/plain",
];

export async function POST(request: NextRequest) {
  try {
    const formData = await request.formData();
    const file = formData.get("file");

    if (!file || !(file instanceof File)) {
      return NextResponse.json(
        { error: "Dosya gönderilmedi." },
        { status: 400 }
      );
    }

    const mimeType = file.type || "application/octet-stream";

    if (!SUPPORTED_MIME_TYPES.includes(mimeType)) {
      return NextResponse.json(
        {
          error: `Desteklenmeyen dosya türü: "${mimeType}". PDF (.pdf), DOCX (.docx) veya TXT (.txt) dosyası yükleyin.`,
        },
        { status: 400 }
      );
    }

    if (file.size > MAX_FILE_SIZE) {
      return NextResponse.json(
        { error: `Dosya çok büyük. Maksimum boyut: 20MB.` },
        { status: 413 }
      );
    }

    if (file.size === 0) {
      return NextResponse.json(
        { error: "Dosya boş." },
        { status: 400 }
      );
    }

    const buffer = Buffer.from(await file.arrayBuffer());

    let text: string;
    try {
      text = await extractTextFromBuffer(buffer, mimeType);
    } catch (err) {
      const message =
        err instanceof Error ? err.message : "Metin çıkarma hatası.";
      return NextResponse.json({ error: message }, { status: 422 });
    }

    let result;
    try {
      result = await analyzeArticleText(text);
    } catch (err) {
      const message =
        err instanceof Error ? err.message : "Analiz hatası.";
      return NextResponse.json(
        { error: `Makale analiz edilirken hata oluştu: ${message}` },
        { status: 502 }
      );
    }

    const validation = AnalysisResultSchema.safeParse(result);
    if (!validation.success) {
      return NextResponse.json(
        {
          error: "Analiz sonucu şema doğrulamasından geçemedi.",
          details: validation.error.issues,
        },
        { status: 500 }
      );
    }

    return NextResponse.json(validation.data);
  } catch (err) {
    const message =
      err instanceof Error ? err.message : "Beklenmeyen hata.";
    return NextResponse.json(
      { error: `Sunucu hatası: ${message}` },
      { status: 500 }
    );
  }
}
