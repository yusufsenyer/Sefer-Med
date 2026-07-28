module Api
  module V1
    class SyntheticSessionsController < ApplicationController
      CHAT_SYSTEM_PROMPT = <<~PROMPT.freeze
        You are a medical dataset consultant. Your job is to help a researcher design a dataset
        for machine learning by asking clarifying questions. You respond in JSON format.

        The JSON must match this exact schema:
        {
          "message": string,
          "ready_to_finalize": boolean,
          "missing_info": [{ "field": string, "question": string }] | null
        }

        Rules:
        - Ask one question at a time to clarify missing details about their dataset.
        - Topics: number of variables, data types, target variable, sample size, class distribution.
        - When you have enough information, set "ready_to_finalize" to true.
        - If more info is needed, explain what's missing and ask a specific question.
        - Keep responses concise and professional. Use Turkish for the message field.

        Return ONLY valid JSON matching exactly the schema above. No other text.
      PROMPT

      FINALIZE_SYSTEM_PROMPT = <<~PROMPT.freeze
        You are a medical dataset schema generator. Based on the following conversation with a researcher,
        generate a final dataset schema for ML model training.

        Return ONLY valid JSON matching this schema:
        {
          "variables": [{ "name": string, "type": "numeric"|"categorical"|"boolean"|"text"|"date", "role": "feature"|"target"|"exclusion" }],
          "estimated_rows": integer,
          "target_variable": string | null,
          "description": string,
          "sample_rows": [{ "variable_name_1": value, "variable_name_2": value, ... }, ...]
        }

        Rules:
        - Extract all variable information from the conversation.
        - Use appropriate data types.
        - Mark the target variable if mentioned.
        - Estimate rows based on conversation context.
        - "sample_rows": example/synthetic rows matching the variables schema, enough to represent the dataset's structure.
          Each key must match a variable name. Use type-appropriate values.
          These are SYNTHETIC example rows for preview, NOT real data.

        Return ONLY valid JSON. No other text.
      PROMPT

      def create
        session = SyntheticDatasetSession.create!(status: "active")
        render json: serialize_session(session), status: :created
      end

      def show
        session = SyntheticDatasetSession.find(params[:id])
        render json: serialize_session(session)
      end

      def messages
        session = SyntheticDatasetSession.find(params[:id])

        unless params[:content].present?
          return render json: { error: "content parametresi gerekli." }, status: :bad_request
        end

        # Save user message
        session.synthetic_dataset_messages.create!(role: "user", content: params[:content])

        # Build conversation history for Groq
        history = session.synthetic_dataset_messages.order(:created_at).map do |msg|
          { role: msg.role, content: msg.content }
        end

        groq = GroqClient.new
        raw = groq.chat(
          system_prompt: CHAT_SYSTEM_PROMPT,
          messages: history
        )

        parsed = JSON.parse(raw)
        validated = DatasetSchema.validate_chat_response!(parsed)

        # Save assistant response
        assistant_msg = session.synthetic_dataset_messages.create!(
          role: "assistant",
          content: validated[:message]
        )

        render json: {
          message: {
            id: assistant_msg.id,
            role: "assistant",
            content: assistant_msg.content,
            created_at: assistant_msg.created_at
          },
          ready_to_finalize: validated[:ready_to_finalize],
          missing_info: validated[:missing_info]
        }
      rescue DatasetSchema::ValidationError => e
        render json: { error: "AI yanıtı doğrulanamadı: #{e.message}" }, status: :bad_gateway
      rescue JSON::ParserError
        render json: { error: "AI geçersiz yanıt döndü." }, status: :bad_gateway
      end

      def finalize
        session = SyntheticDatasetSession.find(params[:id])

        unless session.status == "active"
          return render json: { error: "Bu oturum zaten tamamlanmış." }, status: :bad_request
        end

        history = session.synthetic_dataset_messages.order(:created_at).map do |msg|
          { role: msg.role, content: msg.content }
        end

        if history.empty?
          return render json: { error: "Henüz mesaj yok." }, status: :bad_request
        end

        groq = GroqClient.new
        raw = groq.chat(
          system_prompt: FINALIZE_SYSTEM_PROMPT,
          messages: history
        )

        parsed = JSON.parse(raw)
        validated = DatasetSchema.validate_finalize!(parsed)

        session.update!(
          status: "completed",
          generated_dataset_schema: validated
        )

        dataset = Dataset.create!(
          synthetic_dataset_session: session,
          source_type: "synthetic_chat",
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

        render json: {
          session: serialize_session(session.reload),
          dataset: DatasetsController.new.send(:serialize_dataset, dataset)
        }
      rescue DatasetSchema::ValidationError => e
        render json: { error: "AI yanıtı doğrulanamadı: #{e.message}" }, status: :bad_gateway
      rescue JSON::ParserError
        render json: { error: "AI geçersiz yanıt döndü." }, status: :bad_gateway
      end

      private

      def serialize_session(session)
        {
          id: session.id,
          status: session.status,
          messages: session.synthetic_dataset_messages.order(:created_at).map { |m|
            {
              id: m.id,
              role: m.role,
              content: m.content,
              created_at: m.created_at
            }
          },
          generated_dataset_schema: session.generated_dataset_schema,
          created_at: session.created_at,
          updated_at: session.updated_at
        }
      end
    end
  end
end
