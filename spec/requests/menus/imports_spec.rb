# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Menus::Imports", type: :request do
  let(:valid_json) { File.read(Rails.root.join("spec/fixtures/restaurant_data.json")) }

  describe "POST /menus/import" do
    context "with a raw JSON body" do
      it "returns http success for valid data" do
        post "/menus/import", params: valid_json, headers: { "CONTENT_TYPE" => "application/json" }

        expect(response).to have_http_status(:ok)
      end

      it "returns a success status in the response body" do
        post "/menus/import", params: valid_json, headers: { "CONTENT_TYPE" => "application/json" }

        data = JSON.parse(response.body)

        expect(data["status"]).to eq("success")
      end

      it "returns logs for each item processed" do
        post "/menus/import", params: valid_json, headers: { "CONTENT_TYPE" => "application/json" }

        data = JSON.parse(response.body)

        expect(data["logs"]).to be_an(Array)
        expect(data["logs"].size).to eq(9)
      end

      it "creates data in the database" do
        expect {
          post "/menus/import", params: valid_json, headers: { "CONTENT_TYPE" => "application/json" }
        }.to change(Restaurant, :count).by(2)
         .and change(Menu, :count).by(4)
         .and change(MenuItem, :count).by(7)
      end
    end

    context "with a file upload" do
      let(:file) { Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/restaurant_data.json"), "application/json") }
      it "returns http success" do
        post "/menus/import", params: { file: file }

        expect(response).to have_http_status(:ok)
      end

      it "returns a success status in the response body" do
        post "/menus/import", params: { file: file }

        data = JSON.parse(response.body)
        expect(data["status"]).to eq("success")
      end

      it "returns logs for each item processed" do
        post "/menus/import", params: { file: file }

        data = JSON.parse(response.body)
        expect(data["logs"]).to be_an(Array)
        expect(data["logs"].size).to eq(9)
      end


      it "persists the imported data" do
        post "/menus/import", params: { file: file }

        expect(Restaurant.count).to eq(2)
        expect(Menu.count).to eq(4)
      end
    end

    context "with invalid JSON" do
      it "returns unprocessable entity for invalid JSON with other content type", :aggregate_failures do
        post "/menus/import", params: "not json {{{", headers: { "CONTENT_TYPE" => "text/plain" }

        data = JSON.parse(response.body)
        expect(response).to have_http_status(:unprocessable_content)
        expect(data["status"]).to eq("fail")
        expect(data["error"]).to be_present
      end


      it "returns unprocessable entity for invalid JSON with application/json content type", :aggregate_failures do
        post "/menus/import", params: "not json {{{", headers: { "CONTENT_TYPE" => "application/json" }

        data = JSON.parse(response.body)
        expect(response).to have_http_status(:unprocessable_content)
        expect(data["status"]).to eq("fail")
        expect(data["error"]).to be_present
      end
    end

    context "with no body or file" do
      it "returns unprocessable entity" do
        post "/menus/import"

        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context "with empty restaurants array" do
      it "returns unprocessable entity" do
        post "/menus/import", params: '{"restaurants": []}', headers: { "CONTENT_TYPE" => "application/json" }

        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end
end
