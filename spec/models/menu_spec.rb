require "rails_helper"

RSpec.describe Menu, type: :model do
  describe "associations" do
    it { should belong_to(:restaurant) }
    it { should have_many(:menu_entries).dependent(:destroy) }
    it { should have_many(:menu_items).through(:menu_entries) }
  end

  describe "validations" do
    it { should validate_presence_of(:name) }

    it "enforces name uniqueness scoped to restaurant" do
      restaurant = create(:restaurant)
      create(:menu, name: "Lunch", restaurant: restaurant)

      duplicate = build(:menu, name: "Lunch", restaurant: restaurant)
      expect(duplicate).not_to be_valid
    end

    it "allows the same menu name for different restaurants" do
      create(:menu, name: "Lunch", restaurant: create(:restaurant))

      other_menu = build(:menu, name: "Lunch", restaurant: create(:restaurant))
      expect(other_menu).to be_valid
    end
  end
end
