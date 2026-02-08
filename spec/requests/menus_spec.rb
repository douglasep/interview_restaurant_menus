require 'rails_helper'

RSpec.describe "Menus", type: :request do
  let(:create_menus) { create_list(:menu, 3) }
  let(:menu) { create_menus.first }

  before { create_menus }

  include_examples "simple pagination", :menu

  describe "GET /menus" do
    it "returns a list of menus" do
      get "/menus"

      json = JSON.parse(response.body)

      aggregate_failures "response structure" do
        expect(response).to have_http_status(:success)
        expect(json["data"].length).to eq(3)
      end
    end

    it "returns empty list when no menus exist" do
      Menu.delete_all

      get "/menus"

      json = JSON.parse(response.body)
      expect(json["data"]).to be_empty
    end

    it "returns menu id and name" do
      get "/menus"

      json = JSON.parse(response.body)
      returned_menu = json["data"].first

      aggregate_failures "menu attributes" do
        expect(returned_menu["id"]).to eq(menu.id)
        expect(returned_menu["name"]).to eq(menu.name)
      end
    end
  end

  describe "GET /menus/:id" do
    it "returns http success" do
      get "/menus/#{menu.id}"

      expect(response).to have_http_status(:success)
    end

    it "returns the menu with its attributes" do
      get "/menus/#{menu.id}"

      json = JSON.parse(response.body)
      expect(json["id"]).to eq(menu.id)
      expect(json["name"]).to eq(menu.name)
    end

    it "returns 404 for non-existent menu" do
      get "/menus/999999"

      expect(response).to have_http_status(:not_found)
    end
  end
end
