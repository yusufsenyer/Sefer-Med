import Groq from "groq-sdk";
import { AnalysisResultSchema, type AnalysisResult } from "./schema";

const GROQ_MODEL = "llama-3.1-8b-instant";

const SYSTEM_PROMPT = `You are a medical article analyzer. You extract structured information from medical research papers.

Given the text of a medical article (or a portion of it), return ONLY valid JSON — no markdown, no explanations, no code fences, no extra text.

The JSON must match this exact schema:
{
  "hasDataset": boolean,
  "datasetType": string | null,
  "datasetDescription": string | null,
  "algorithms": [{ "name": string, "mentioned_as": string }],
  "confidence": "high" | "medium" | "low",
  "rawSummary": string
}

Rules:
- "hasDataset": true if the study uses any data source (clinical records, imaging, genomic data, surveys, registries, synthetic data, etc.)
- "datasetType": describe the dataset type (e.g. "clinical records", "imaging/radiology", "genomic", "synthetic", "registry-based retrospective"). null if hasDataset is false.
- "datasetDescription": 1-2 sentence description of the dataset (who collected it, sample size, source). null if hasDataset is false.
- "algorithms": list ALL machine learning algorithms or statistical methods mentioned. Use the exact phrasing from the text in "mentioned_as", and a normalized name in "name". If none, return an empty array [].
- "confidence": your confidence in the extraction. "high" if clearly stated, "medium" if implied, "low" if uncertain.
- "rawSummary": 2-3 sentence summary of the methodology section.

Return ONLY valid JSON. No other text.`;

export async function analyzeArticleText(text: string): Promise<AnalysisResult> {
  const groq = new Groq({
    apiKey: process.env.GROQ_API_KEY,
  });

  const attempt = async (): Promise<AnalysisResult> => {
    const completion = await groq.chat.completions.create({
      model: GROQ_MODEL,
      messages: [
        { role: "system", content: SYSTEM_PROMPT },
        {
          role: "user",
          content: `Analyze the following medical article text and return structured JSON as specified:\n\n${text}`,
        },
      ],
      temperature: 0.1,
      response_format: { type: "json_object" },
    });

    const raw = completion.choices[0]?.message?.content;
    if (!raw) {
      throw new Error("Groq API boş yanıt döndü.");
    }

    let parsed: unknown;
    try {
      parsed = JSON.parse(raw);
    } catch {
      const jsonMatch = raw.match(/```(?:json)?\s*([\s\S]*?)```/);
      if (jsonMatch) {
        parsed = JSON.parse(jsonMatch[1].trim());
      } else {
        throw new Error("LLM yanıtı geçerli JSON içermiyor.");
      }
    }

    return AnalysisResultSchema.parse(parsed);
  };

  try {
    return await attempt();
  } catch (err) {
    if (err instanceof Error && err.name === "ZodError") {
      return await attempt();
    }
    throw err;
  }
}
