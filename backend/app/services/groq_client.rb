class GroqClient
  class ApiError < StandardError; end

  GROQ_MODEL = "llama-3.1-8b-instant"
  GROQ_API_URL = "https://api.groq.com/openai/v1/chat/completions"

  ANALYSIS_SYSTEM_PROMPT = <<~PROMPT.freeze
    You are a medical article analyzer. You extract structured information from medical research papers.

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

    Return ONLY valid JSON. No other text.
  PROMPT

  def self.analyze(text)
    new.analyze(text)
  end

  def initialize
    @api_key = ENV["GROQ_API_KEY"]
    raise ApiError, "GROQ_API_KEY environment variable is not set" if @api_key.blank?
  end

  def analyze(text)
    attempt_analysis(text)
  rescue AnalysisSchema::ValidationError
    attempt_analysis(text)
  end

  # Chat mode: multi-message conversation with custom system prompt and JSON response format
  def chat(system_prompt:, messages:, response_format: { type: "json_object" })
    groq_messages = [ { role: "system", content: system_prompt } ]
    messages.each do |msg|
      groq_messages << { role: msg[:role], content: msg[:content] }
    end

    response = Faraday.post(GROQ_API_URL,
      {
        model: GROQ_MODEL,
        messages: groq_messages,
        temperature: 0.1,
        response_format: response_format
      }.to_json,
      {
        "Content-Type" => "application/json",
        "Authorization" => "Bearer #{@api_key}"
      }
    )

    unless response.success?
      raise ApiError, "Groq API returned status #{response.status}: #{response.body}"
    end

    body = JSON.parse(response.body)
    content = body.dig("choices", 0, "message", "content")

    if content.nil? || content.strip.empty?
      raise ApiError, "Groq API boş yanıt döndü."
    end

    content
  rescue Faraday::TimeoutError => e
    raise ApiError, "Groq API timeout: #{e.message}"
  rescue Faraday::ConnectionFailed => e
    raise ApiError, "Groq API connection failed: #{e.message}"
  end

  private

  def attempt_analysis(text)
    response = Faraday.post(GROQ_API_URL,
      {
        model: GROQ_MODEL,
        messages: [
          { role: "system", content: ANALYSIS_SYSTEM_PROMPT },
          { role: "user", content: "Analyze the following medical article text and return structured JSON as specified:\n\n#{text}" }
        ],
        temperature: 0.1,
        response_format: { type: "json_object" }
      }.to_json,
      {
        "Content-Type" => "application/json",
        "Authorization" => "Bearer #{@api_key}"
      }
    )

    unless response.success?
      raise ApiError, "Groq API returned status #{response.status}: #{response.body}"
    end

    body = JSON.parse(response.body)
    content = body.dig("choices", 0, "message", "content")

    if content.nil? || content.strip.empty?
      raise ApiError, "Groq API boş yanıt döndü."
    end

    parsed = parse_json(content)
    AnalysisSchema.validate!(parsed)
    parsed
  rescue Faraday::TimeoutError => e
    raise ApiError, "Groq API timeout: #{e.message}"
  rescue Faraday::ConnectionFailed => e
    raise ApiError, "Groq API connection failed: #{e.message}"
  rescue JSON::ParserError
    json_match = content.match(/```(?:json)?\s*([\s\S]*?)```/)
    if json_match
      parsed = JSON.parse(json_match[1].strip)
      AnalysisSchema.validate!(parsed)
      return parsed
    end
    raise ApiError, "LLM yanıtı geçerli JSON içermiyor."
  end

  def parse_json(raw)
    JSON.parse(raw)
  rescue JSON::ParserError
    json_match = raw.match(/```(?:json)?\s*([\s\S]*?)```/)
    if json_match
      JSON.parse(json_match[1].strip)
    else
      raise
    end
  end
end
