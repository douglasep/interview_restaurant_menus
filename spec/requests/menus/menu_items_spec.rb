require 'rails_helper'

RSpec.describe "Menus::MenuItems", type: :request do
  let!(:create_menu) { create(:menu) }
  let!(:create_menu_entries) do
    create_list(:menu_item, 3, restaurant: create_menu.restaurant).map do |item|
      create(:menu_entry, menu: create_menu, menu_item: item)
    end
  end

  let(:menu) { create_menu }
  let(:first_entry) { create_menu_entries.first }
  let(:menu_item) { first_entry.menu_item }

  describe "GET /menus/:menu_id/menu_items" do
    it "returns http success" do
      get "/menus/#{menu.id}/menu_items"

      expect(response).to have_http_status(:success)
    end

    it "returns a list of menu items" do
      get "/menus/#{menu.id}/menu_items"

      data = JSON.parse(response.body)
      expect(data.length).to eq(3)
    end

    it "returns empty list when no menu items exist" do
      MenuEntry.delete_all
      MenuItem.delete_all

      get "/menus/#{menu.id}/menu_items"

      data = JSON.parse(response.body)
      expect(data).to be_empty
    end

    it "returns menu item attributes with price from menu entry", :aggregate_failures do
      get "/menus/#{menu.id}/menu_items"

      data = JSON.parse(response.body)
      returned_item = data.find { |i| i["id"] == menu_item.id }
      expect(returned_item["id"]).to eq(menu_item.id)
      expect(returned_item["name"]).to eq(menu_item.name)
      expect(returned_item["price"]).to eq(first_entry.price.to_s)
    end
  end
end
