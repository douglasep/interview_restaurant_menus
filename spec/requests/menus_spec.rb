require 'rails_helper'

RSpec.describe "Menus", type: :request do
  let(:create_menus) { create_list(:menu, 3) }
  let(:menu) { create_menus.first }

  before { create_menus }

  describe "GET /menus" do
    it "returns a list of menus" do
      get "/menus"

      data = JSON.parse(response.body)

      aggregate_failures "response structure" do
        expect(response).to have_http_status(:success)
        expect(data.length).to eq(3)
      end
    end

    it "returns empty list when no menus exist" do
      Menu.delete_all

      get "/menus"

      data = JSON.parse(response.body)
      expect(data).to be_empty
    end

    it "returns menu id and name" do
      get "/menus"

      data = JSON.parse(response.body)
      returned_menu = data.first

      aggregate_failures "menu attributes" do
        expect(returned_menu["id"]).to eq(menu.id)
        expect(returned_menu["name"]).to eq(menu.name)
        expect(returned_menu["restaurant_id"]).to eq(menu.restaurant_id)
      end
    end

    context "filtering by restaurant_id" do
      let!(:italian_restaurant) { create(:restaurant, name: "Italian Kitchen") }
      let!(:japanese_restaurant) { create(:restaurant, name: "Japanese Sushi Bar") }
      let!(:menu_italian_lunch) { create(:menu, name: "Lunch", restaurant: italian_restaurant) }
      let!(:menu_italian_dinner) { create(:menu, name: "Dinner", restaurant: italian_restaurant) }
      let!(:menu_japanese_omakase) { create(:menu, name: "Omakase", restaurant: japanese_restaurant) }

      it "returns only menus for the specified restaurant" do
        get "/menus?restaurant_id=#{italian_restaurant.id}"

        data = JSON.parse(response.body)

        aggregate_failures "filtered results" do
          expect(response).to have_http_status(:success)
          expect(data.length).to eq(2)
          expect(data.map { |m| m["id"] }).to contain_exactly(menu_italian_lunch.id, menu_italian_dinner.id)
          expect(data.all? { |m| m["restaurant_id"] == italian_restaurant.id }).to be true
        end
      end

      it "returns empty list when restaurant has no menus" do
        brazilian_restaurant = create(:restaurant, name: "Feijoada Baiana")

        get "/menus?restaurant_id=#{brazilian_restaurant.id}"

        data = JSON.parse(response.body)
        expect(data).to be_empty
      end

      it "returns all menus from both restaurants when no filter is applied" do
        get "/menus"

        data = JSON.parse(response.body)
        expect(data.length).to be >= 5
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

      data = JSON.parse(response.body)
      expect(data["id"]).to eq(menu.id)
      expect(data["name"]).to eq(menu.name)
    end

    it "returns 404 for non-existent menu" do
      get "/menus/999999"

      expect(response).to have_http_status(:not_found)
    end
  end
end
