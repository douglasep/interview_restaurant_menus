# frozen_string_literal: true

require "rails_helper"

RSpec.describe MenuImportService, type: :service do
  let(:valid_json) { JSON.parse(File.read(Rails.root.join("spec/fixtures/restaurant_data.json"))) }

  describe ".call" do
    context "with the restaurant_data.json fixture" do
      let(:result) { described_class.call(valid_json) }

      it "returns a successful result" do
        expect(result).to be_success
      end

      it "creates the expected restaurants" do
        result
        expect(Restaurant.pluck(:name)).to match_array([ "Poppo's Cafe", "Casa del Poppo" ])
      end

      it "creates the expected menus", :aggregate_failures do
        result
        expect(Menu.count).to eq(4)
        expect(Menu.pluck(:name)).to match_array(%w[lunch dinner lunch dinner])
      end

      it "creates unique menu items per restaurant", :aggregate_failures do
        result

        poppos = Restaurant.find_by(name: "Poppo's Cafe")
        casa   = Restaurant.find_by(name: "Casa del Poppo")

        expect(poppos.menu_items.pluck(:name)).to match_array([ "Burger", "Small Salad", "Large Salad" ])
        expect(casa.menu_items.pluck(:name)).to match_array([ "Chicken Wings", "Burger", "Mega \"Burger\"", "Lobster Mac & Cheese" ])
      end

      it "links menu items to menus via menu entries" do
        result

        poppos = Restaurant.find_by(name: "Poppo's Cafe")
        lunch = poppos.menus.find_by(name: "lunch")

        expect(lunch.menu_items.pluck(:name)).to match_array([ "Burger", "Small Salad" ])
      end

      it "stores per-menu pricing on menu entries", :aggregate_failures do
        result

        poppos = Restaurant.find_by(name: "Poppo's Cafe")
        burger = poppos.menu_items.find_by(name: "Burger")

        lunch_entry  = MenuEntry.find_by(menu: poppos.menus.find_by(name: "lunch"), menu_item: burger)
        dinner_entry = MenuEntry.find_by(menu: poppos.menus.find_by(name: "dinner"), menu_item: burger)

        expect(lunch_entry.price).to eq(9.00)
        expect(dinner_entry.price).to eq(15.00)
      end

      it "skips duplicate items within the same menu", :aggregate_failures do
        result
        skipped_logs = result.logs.select { |l| l[:status] == "skipped" }
        expect(skipped_logs.size).to eq(1)
        expect(skipped_logs.first[:item]).to eq("Chicken Wings")
      end

      it "returns a log entry for every item processed", :aggregate_failures do
        expect(result.logs).to be_an(Array)
        expect(result.logs.size).to eq(9) # 2+2 + 3+2 items in the JSON (including the duplicate)
      end

      it "logs contain required fields", :aggregate_failures do
        result.logs.each do |log|
          expect(log).to have_key(:status)
          expect(log).to have_key(:message)
          expect(%w[success fail skipped]).to include(log[:status])
        end
      end
    end

    context "with missing restaurants key" do
      it "returns a failure result", :aggregate_failures do
        json = build(:menu_import_json, :missing_restaurants_key)
        result = described_class.call(json)

        expect(result).not_to be_success
        expect(result.error).to match(/empty/)
      end
    end

    context "with empty restaurants array" do
      it "returns a failure result" do
        json = build(:menu_import_json, :empty_restaurants)
        result = described_class.call(json)

        expect(result).not_to be_success
      end
    end

    context "with blank restaurant name", :aggregate_failures do
      it "logs a failure for the blank restaurant" do
        json = build(:menu_import_json, :blank_restaurant_name)
        result = described_class.call(json)

        expect(result.logs.first[:status]).to eq("fail")
        expect(result.logs.first[:message]).to match(/blank/)
      end
    end

    context "with blank menu name" do
      it "logs a failure for the blank menu" do
        json = build(:menu_import_json, :blank_menu_name)
        result = described_class.call(json)

        expect(result.logs.first[:status]).to eq("fail")
        expect(result.logs.first[:message]).to match(/blank/)
      end
    end

    context "with missing item price" do
      it "logs a failure for the item" do
        json = build(:menu_import_json, :missing_item_price)
        result = described_class.call(json)

        expect(result.logs.first[:status]).to eq("fail")
        expect(result.logs.first[:message]).to match(/price/)
      end
    end

    context "with 'dishes' key instead of 'menu_items'" do
      it "successfully imports items from the dishes key" do
        json = build(:menu_import_json, :with_dishes_key)
        result = described_class.call(json)

        expect(result).to be_success
        expect(MenuItem.find_by(name: "Steak")).to be_present
      end
    end

    context "idempotency" do
      it "does not create duplicates when run twice" do
        described_class.call(valid_json)
        described_class.call(valid_json)

        expect(Restaurant.count).to eq(2)
        expect(Menu.count).to eq(4)
      end
    end
  end
end
