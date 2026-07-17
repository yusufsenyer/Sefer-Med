import { PDFParse } from "pdf-parse";
import mammoth from "mammoth";

const MAX_CHARS = 15_000;

const METHODS_KEYWORDS = [
  "methods",
  "method",
  "methodology",
  "study design",
  "study population",
  "material and methods",
  "materials and methods",
  "patients and methods",
  "experimental setup",
  "experimental design",
];

const RESULTS_KEYWORDS = [
  "results",
  "findings",
  "outcomes",
  "result",
];

function prioritizeRelevantSections(text: string): string {
  const lower = text.toLowerCase();

  let methodsIndex = -1;
  let methodsEndIndex = -1;
  for (const kw of METHODS_KEYWORDS) {
    const idx = lower.indexOf(kw);
    if (idx !== -1 && (methodsIndex === -1 || idx < methodsIndex)) {
      methodsIndex = idx;
    }
  }
  if (methodsIndex === -1) return text;

  const afterMethods = lower.slice(methodsIndex + 1);
  for (const kw of RESULTS_KEYWORDS) {
    const idx = afterMethods.indexOf(kw);
    if (idx !== -1) {
      const globalIdx = methodsIndex + 1 + idx;
      if (methodsEndIndex === -1 || globalIdx < methodsEndIndex) {
        methodsEndIndex = globalIdx;
      }
    }
  }

  if (methodsEndIndex === -1) {
    const section = text.slice(methodsIndex);
    return section.length > MAX_CHARS ? section.slice(0, MAX_CHARS) : section;
  }

  const section = text.slice(methodsIndex, methodsEndIndex + 5000);
  return section.length > MAX_CHARS ? section.slice(0, MAX_CHARS) : section;
}

export async function extractTextFromBuffer(
  buffer: Buffer,
  mimeType: string
): Promise<string> {
  let text: string;

  switch (mimeType) {
    case "application/pdf": {
      const pdf = new PDFParse({ data: buffer });
      try {
        const result = await pdf.getText();
        text = result.text;
      } finally {
        await pdf.destroy();
      }
      break;
    }

    case "application/vnd.openxmlformats-officedocument.wordprocessingml.document": {
      const result = await mammoth.extractRawText({ buffer });
      text = result.value;
      break;
    }

    case "text/plain": {
      text = buffer.toString("utf-8");
      break;
    }

    default:
      throw new Error(
        `Desteklenmeyen dosya türü: "${mimeType}". PDF (.pdf), DOCX (.docx) veya TXT (.txt) dosyası yükleyin.`
      );
  }

  if (!text || text.trim().length === 0) {
    throw new Error("Dosyadan metin çıkarılamadı. Dosya boş veya okunamıyor olabilir.");
  }

  if (text.length > MAX_CHARS) {
    text = prioritizeRelevantSections(text);
  }

  return text;
}
