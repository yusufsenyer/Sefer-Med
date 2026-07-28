require "rails_helper"

RSpec.describe "Api::V1::Analyses", type: :request do
  let(:fixture_path) { Rails.root.join("spec/fixtures/files") }
  let(:valid_txt_file) { Rack::Test::UploadedFile.new(fixture_path.join("sample_article.txt"), "text/plain") }
  let(:groq_response) do
    {
      choices: [
        {
          message: {
            content: {
              hasDataset: true,
              datasetType: "clinical records",
              datasetDescription: "Retrospective cohort of 5,247 heart failure patients from 3 hospitals.",
              algorithms: [
                { name: "Random Forest", mentioned_as: "Random Forest" },
                { name: "Logistic Regression", mentioned_as: "Logistic Regression" }
              ],
              confidence: "high",
              rawSummary: "A retrospective cohort study using EHR data from 3 hospitals with 5,247 HF patients."
            }.to_json
          }
        }
      ]
    }.to_json
  end

  before do
    stub_request(:post, "https://api.groq.com/openai/v1/chat/completions")
      .to_return(status: 200, body: groq_response, headers: { "Content-Type" => "application/json" })
  end

  describe "POST /api/v1/analyses" do
    context "with a valid TXT file" do
      it "returns 201 and creates records" do
        expect {
          post "/api/v1/analyses", params: { file: valid_txt_file }
        }.to change(Article, :count).by(1)
         .and change(Analysis, :count).by(1)
         .and change(Algorithm, :count).by(2)

        expect(response).to have_http_status(:created)
      end

      it "returns the same JSON shape as the Next.js backend" do
        post "/api/v1/analyses", params: { file: valid_txt_file }

        json = response.parsed_body
        expect(json).to have_key("hasDataset")
        expect(json).to have_key("datasetType")
        expect(json).to have_key("datasetDescription")
        expect(json).to have_key("algorithms")
        expect(json["algorithms"].first).to have_key("name")
        expect(json["algorithms"].first).to have_key("mentioned_as")
        expect(json).to have_key("confidence")
        expect(json).to have_key("rawSummary")
        expect(json).to have_key("id")
        expect(json).to have_key("article")
        expect(json["article"]).to have_key("filename")
      end
    end

    context "with no file" do
      it "returns 400" do
        post "/api/v1/analyses", params: {}

        expect(response).to have_http_status(:bad_request)
        expect(response.parsed_body["error"]).to eq("Dosya gönderilmedi.")
      end
    end

    context "with unsupported file type" do
      let(:png_file) { Rack::Test::UploadedFile.new(fixture_path.join("sample_article.txt"), "image/png") }

      it "returns 400" do
        post "/api/v1/analyses", params: { file: png_file }

        expect(response).to have_http_status(:bad_request)
        expect(response.parsed_body["error"]).to include("Desteklenmeyen dosya türü")
      end
    end

    context "with an empty body in TextExtractor" do
      it "returns 422" do
        # Use a real file that reads fine but stub text extraction to raise
        allow(TextExtractor).to receive(:call).and_raise(TextExtractor::EmptyFileError, "metin yok")
        post "/api/v1/analyses", params: { file: valid_txt_file }

        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.parsed_body["error"]).to include("metin yok")
      end
    end

    context "with a file exceeding size limit" do
      it "returns 413" do
        allow_any_instance_of(ActionDispatch::Http::UploadedFile).to receive(:size).and_return(21 * 1024 * 1024)

        post "/api/v1/analyses", params: { file: valid_txt_file }

        expect(response).to have_http_status(413)
        expect(response.parsed_body["error"]).to include("Maksimum boyut: 20MB")
      end
    end

    context "when Groq API returns an error" do
      before do
        stub_request(:post, "https://api.groq.com/openai/v1/chat/completions")
          .to_return(status: 500, body: { error: "Internal Server Error" }.to_json)
      end

      it "returns 502" do
        post "/api/v1/analyses", params: { file: valid_txt_file }

        expect(response).to have_http_status(:bad_gateway)
        expect(response.parsed_body["error"]).to include("Makale analiz edilirken hata oluştu")
      end
    end

    context "when Groq API times out" do
      before do
        stub_request(:post, "https://api.groq.com/openai/v1/chat/completions")
          .to_timeout
      end

      it "returns 502" do
        post "/api/v1/analyses", params: { file: valid_txt_file }

        expect(response).to have_http_status(:bad_gateway)
        expect(response.parsed_body["error"]).to include("Makale analiz edilirken hata oluştu")
      end
    end
  end

  describe "GET /api/v1/analyses" do
    it "lists analyses" do
      post "/api/v1/analyses", params: { file: valid_txt_file }

      get "/api/v1/analyses"

      expect(response).to have_http_status(:ok)
      json = response.parsed_body
      expect(json).to be_an(Array)
      expect(json.length).to eq(1)
      expect(json.first).to have_key("hasDataset")
    end
  end

  describe "GET /api/v1/analyses/:id" do
    it "returns a single analysis" do
      post "/api/v1/analyses", params: { file: valid_txt_file }
      id = response.parsed_body["id"]

      get "/api/v1/analyses/#{id}"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["id"]).to eq(id)
    end

    it "returns 404 for non-existent analysis" do
      get "/api/v1/analyses/0"

      expect(response).to have_http_status(:not_found)
    end
  end
end
