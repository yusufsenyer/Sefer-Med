import { z } from "zod";

export const AnalysisResultSchema = z.object({
  hasDataset: z.boolean(),
  datasetType: z.string().nullable(),
  datasetDescription: z.string().nullable(),
  algorithms: z.array(
    z.object({
      name: z.string(),
      mentioned_as: z.string(),
    })
  ),
  confidence: z.enum(["high", "medium", "low"]),
  rawSummary: z.string(),
});

export type AnalysisResult = z.infer<typeof AnalysisResultSchema>;
