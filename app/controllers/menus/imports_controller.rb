module Menus
  class ImportsController < ApplicationController
    # Accepts as payload:
    #   - A JSON file upload (multipart/form-data with a `file` param)
    #   - A raw JSON body    (Content-Type: application/json)
    def create
      json_string = extract_json

      if json_string.blank?
        render json: { status: "fail", error: "No JSON provided. Send a 'file' param or a JSON body." }, status: :unprocessable_content
        return
      end

      result = MenuImportService.call(json_string)

      if result.success?
        render json: { status: "success", logs: result.logs }, status: :ok
      else
        render json: { status: "fail", error: result.error, logs: result.logs }, status: :unprocessable_content
      end
    rescue ActionDispatch::Http::Parameters::ParseError, JSON::ParserError => e
      render json: { status: "fail", error: "Invalid JSON: #{e.message}", logs: [] }, status: :unprocessable_content
    end

    private

    def extract_json
      if params[:file].present?
        JSON.parse(params[:file].read)
      else
        request.request_parameters
      end
    end
  end
end
