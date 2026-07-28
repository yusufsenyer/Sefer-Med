module Api
  module V1
    class AnalysesController < ApplicationController
      def index
        analyses = Analysis.includes(:article, :algorithms).order(created_at: :desc)
        render json: analyses.map { serialize_analysis(_1) }
      end

      def show
        analysis = Analysis.includes(:article, :algorithms).find_by!(id: params[:id])
        render json: serialize_analysis(analysis)
      rescue ActiveRecord::RecordNotFound => e
        render json: { error: e.message }, status: :not_found
      end

      def create
        file = params[:file]

        # 1. Dosya var mı?
        if file.blank?
          return render json: { error: "Dosya gönderilmedi." }, status: :bad_request
        end

        # 2. MIME türü kontrolü
        mime_type = file.content_type || "application/octet-stream"
        unless SUPPORTED_MIME_TYPES.include?(mime_type)
          return render json: {
            error: "Desteklenmeyen dosya türü: \"#{mime_type}\". PDF (.pdf), DOCX (.docx) veya TXT (.txt) dosyası yükleyin."
          }, status: :bad_request
        end

        # 3. Boş dosya kontrolü
        if file.size == 0
          return render json: { error: "Dosya boş." }, status: :bad_request
        end

        # 4. Boyut limiti (20MB)
        if file.size > 20 * 1024 * 1024
          return render json: { error: "Dosya çok büyük. Maksimum boyut: 20MB." }, status: 413
        end

        # 5. Metin çıkar
        text = begin
          TextExtractor.call(file)
        rescue TextExtractor::UnsupportedFileError => e
          return render json: { error: e.message }, status: :bad_request
        rescue TextExtractor::EmptyFileError => e
          return render json: { error: e.message }, status: :unprocessable_entity
        end

        # 6. AI analizi
        raw_result = begin
          GroqClient.analyze(text)
        rescue GroqClient::ApiError => e
          return render json: { error: "Makale analiz edilirken hata oluştu: #{e.message}" }, status: :bad_gateway
        end

        # 7. Şema doğrulama
        result = begin
          AnalysisSchema.validate!(raw_result)
        rescue AnalysisSchema::ValidationError => e
          return render json: {
            error: "Analiz sonucu şema doğrulamasından geçemedi.",
            details: e.message
          }, status: :internal_server_error
        end

        article = nil
        analysis_record = nil
        dataset_record = nil
        ActiveRecord::Base.transaction do
          article = Article.create!(
            filename: file.original_filename,
            file_type: mime_type,
            file_size: file.size
          )

          analysis_record = article.create_analysis!(
            has_dataset: result[:hasDataset],
            dataset_type: result[:datasetType],
            dataset_description: result[:datasetDescription],
            confidence: result[:confidence],
            raw_summary: result[:rawSummary],
            status: "completed"
          )

          (result[:algorithms] || []).each do |alg|
            analysis_record.algorithms.create!(
              name: alg[:name],
              mentioned_as: alg[:mentioned_as]
            )
          end

          # 2a: Auto-create Dataset when analysis finds a dataset
          if analysis_record.has_dataset?
            dataset_record = Dataset.create!(
              analysis: analysis_record,
              source_type: :article_extracted,
              status: :completed,
              raw_metadata: {
                dataset_type: analysis_record.dataset_type,
                dataset_description: analysis_record.dataset_description
              }
            )
          end
        end

        # 2a: Try to extract variable-level info from the article text
        if dataset_record && text.present?
          begin
            groq = GroqClient.new
            raw_vars = groq.chat(
              system_prompt: EXTRACT_VARIABLES_PROMPT,
              messages: [ { role: "user", content: "Extract variables from this medical article text:\n\n#{text}" } ]
            )
            parsed_vars = JSON.parse(raw_vars)
            validated_vars = DatasetSchema.validate_extract_variables!(parsed_vars)
            dataset_record.update!(
              raw_metadata: dataset_record.raw_metadata.merge({
                variables: validated_vars[:variables],
                variable_extraction_message: validated_vars[:message]
              })
            )
          rescue => e
            # Variable extraction is best-effort; don't fail the whole request
            Rails.logger.warn "[2a Variable Extraction] Failed: #{e.message}"
          end
        end

        render json: serialize_analysis(analysis_record, dataset_record), status: :created
      end

      private

      SUPPORTED_MIME_TYPES = [
        "application/pdf",
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
        "text/plain",
      ].freeze

      EXTRACT_VARIABLES_PROMPT = <<~PROMPT.freeze
        You are a medical data analyst. Given a medical article text, extract any variables or features
        mentioned in the study. Only extract variables that are explicitly described or clearly implied.

        Return ONLY valid JSON matching this schema:
        {
          "variables": [{ "name": string, "type": "numeric"|"categorical"|"boolean"|"text"|"date", "role": "feature"|"target"|"exclusion" }],
          "message": string | null
        }

        Rules:
        - "variables": list of variables mentioned in the article. If no clear variables are found, return an empty array [].
          Do NOT invent variables.
        - "type": use appropriate data type. Use "categorical" for any discrete/grouped values.
          "numeric" for continuous values.
        - "role": "target" if it's the outcome variable being predicted.
        - "message": if you cannot find variables, set this to "Makalede değişken düzeyinde detay bulunamadı."
          If you find them, set to null or leave out.

        Be honest — if the article doesn't describe specific variables, return [] as variables.
        Return ONLY valid JSON.
      PROMPT

      def serialize_analysis(analysis, dataset_record = nil)
        {
          id: analysis.id,
          analysisId: analysis.id,
          hasDataset: analysis.has_dataset,
          datasetType: analysis.dataset_type,
          datasetDescription: analysis.dataset_description,
          algorithms: analysis.algorithms.map { |a|
            { name: a.name, mentioned_as: a.mentioned_as }
          },
          confidence: analysis.confidence,
          rawSummary: analysis.raw_summary,
          status: analysis.status,
          article: {
            filename: analysis.article.filename,
            fileType: analysis.article.file_type,
            fileSize: analysis.article.file_size
          },
          createdAt: analysis.created_at,
          updatedAt: analysis.updated_at,
          datasetId: dataset_record&.id
        }
      end
    end
  end
end
