require 'rails_helper'

RSpec.describe "MenuItems", type: :request do
  let!(:create_menu) { create(:menu) }
  let!(:create_menu_items) do
    create_list(:menu_item, 3, restaurant: create_menu.restaurant).each do |item|
      create(:menu_entry, menu: create_menu, menu_item: item)
    end
  end

  let(:menu) { create_menu }
  let(:menu_item) { create_menu_items.first }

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

    it "returns menu item attributes" do
      get "/menus/#{menu.id}/menu_items"

      data = JSON.parse(response.body)
      returned_item = data.first

      aggregate_failures "menu item attributes" do
        expect(returned_item["id"]).to eq(menu_item.id)
        expect(returned_item["name"]).to eq(menu_item.name)
        expect(returned_item["price"]).to eq(menu_item.price.to_s)
      end
    end
  end
end
