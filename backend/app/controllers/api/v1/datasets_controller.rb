module Api
  module V1
    class DatasetsController < ApplicationController
      SUPPORTED_UPLOAD_MIME_TYPES = [
        "text/csv",
        "application/vnd.ms-excel",
        "application/json",
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
      ].freeze

      def show
        dataset = Dataset.find(params[:id])
        render json: serialize_dataset(dataset)
      end

      def manual_upload
        file = params[:file]

        if file.blank?
          return render json: { error: "Dosya gönderilmedi." }, status: :bad_request
        end

        mime_type = file.content_type || "application/octet-stream"
        unless SUPPORTED_UPLOAD_MIME_TYPES.include?(mime_type)
          return render json: {
            error: "Desteklenmeyen dosya türü: \"#{mime_type}\". CSV, JSON veya XLSX dosyası yükleyin."
          }, status: :bad_request
        end

        begin
          parsed = DatasetParser.parse(file)
        rescue DatasetParser::ParseError => e
          return render json: { error: e.message }, status: :unprocessable_entity
        end

        dataset = Dataset.create!(
          source_type: "manual_upload",
          total_rows: parsed[:total_rows],
          total_columns: parsed[:total_columns],
          target_column: parsed[:target_column],
          status: "completed",
          raw_metadata: {
            columns: parsed[:columns],
            sample_rows: parsed[:sample_rows]
          }
        )

        render json: serialize_dataset(dataset), status: :created
      end

      def generate_from_article
        unless params[:analysis_id].present?
          return render json: { error: "analysis_id parametresi gerekli." }, status: :bad_request
        end

        analysis = Analysis.find(params[:analysis_id])

        # Build prompt from analysis data
        article_text = build_generation_prompt(analysis)

        groq = GroqClient.new
        raw = groq.chat(
          system_prompt: GENERATION_SYSTEM_PROMPT,
          messages: [ { role: "user", content: article_text } ]
        )

        parsed = JSON.parse(raw)
        validated = DatasetSchema.validate_generate!(parsed)

        dataset = Dataset.create!(
          analysis: analysis,
          source_type: "article_generated",
          total_rows: validated[:estimated_rows],
          total_columns: validated[:variables].length,
          target_column: validated[:target_variable],
          status: "completed",
          raw_metadata: {
            variables: validated[:variables],
            description: validated[:description],
            sample_rows: validated[:sample_rows],
            ai_generated: true
          }
        )

        render json: serialize_dataset(dataset), status: :created
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Analysis bulunamadı." }, status: :not_found
      rescue DatasetSchema::ValidationError => e
        render json: { error: "AI yanıtı doğrulanamadı: #{e.message}" }, status: :bad_gateway
      rescue JSON::ParserError
        render json: { error: "AI geçersiz yanıt döndü." }, status: :bad_gateway
      end

      private

      GENERATION_SYSTEM_PROMPT = <<~PROMPT.freeze
        You are a medical dataset schema generator. Given a medical article's analysis,
        generate a plausible dataset schema that could be used for ML model training.

        Return ONLY valid JSON matching this schema:
        {
          "variables": [{ "name": string, "type": "numeric"|"categorical"|"boolean"|"text"|"date", "role": "feature"|"target"|"exclusion" }],
          "estimated_rows": integer,
          "target_variable": string | null,
          "description": string,
          "sample_rows": [{ "variable_name_1": value, "variable_name_2": value, ... }, ...]
        }

        Rules:
        - "variables": list of columns likely present in the dataset described by the article.
        - "type": use appropriate data type for each variable.
        - "role": mark one as "target" if a clear outcome variable exists, otherwise null.
        - "estimated_rows": realistic sample size based on the article.
        - "description": 1-2 sentence description of the dataset.
        - "sample_rows": example/synthetic rows matching the variables schema, enough to represent the dataset's structure.
          Each key must match a variable name from the "variables" array.
          Use type-appropriate values (numeric fields get numbers, categorical get one of the plausible categories,
          boolean gets true/false, text gets short strings, date gets ISO date strings).
          These are SYNTHETIC example rows for preview purposes, NOT real patient data.

        Return ONLY valid JSON.
      PROMPT

      def build_generation_prompt(analysis)
        <<~TEXT
          Article analysis results:
          - Dataset exists: #{analysis.has_dataset}
          - Dataset type: #{analysis.dataset_type}
          - Dataset description: #{analysis.dataset_description}
          - Methodology: #{analysis.raw_summary}
          - Algorithms mentioned: #{analysis.algorithms.map(&:name).join(", ")}

          Based on this information, generate a dataset schema.
        TEXT
      end

      def serialize_dataset(dataset)
        {
          id: dataset.id,
          source_type: dataset.source_type,
          total_rows: dataset.total_rows,
          total_columns: dataset.total_columns,
          target_column: dataset.target_column,
          status: dataset.status,
          ai_generated: dataset.raw_metadata&.dig("ai_generated") || false,
          class_imbalance_ratio: dataset.class_imbalance_ratio,
          analysis_id: dataset.analysis_id,
          raw_metadata: dataset.raw_metadata,
          created_at: dataset.created_at,
          updated_at: dataset.updated_at
        }
      end
    end
  end
end
