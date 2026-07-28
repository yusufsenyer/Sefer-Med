class ApplicationController < ActionController::API
  rescue_from ActionController::ParameterMissing do |e|
    render json: { error: e.message }, status: :bad_request
  end

  rescue_from ActiveRecord::RecordNotFound do |e|
    render json: { error: e.message }, status: :not_found
  end

  rescue_from ActionDispatch::Http::Parameters::ParseError do |e|
    render json: { error: "Geçersiz istek formatı." }, status: :bad_request
  end

  rescue_from StandardError do |e|
    render json: { error: "Sunucu hatası: #{e.message}" }, status: :internal_server_error
  end
end
