require 'rails_helper'

RSpec.describe MenuItem, type: :model do
  let(:restaurant) { create(:restaurant) }
  subject { build(:menu_item, restaurant: restaurant) }

  describe "associations" do
    it { should belong_to(:restaurant) }
    it { should have_many(:menu_entries).dependent(:destroy) }
    it { should have_many(:menus).through(:menu_entries) }
  end

  describe "validations" do
    it { should validate_presence_of(:name) }
    it { should validate_numericality_of(:price).is_greater_than_or_equal_to(0) }

    it "is valid with valid attributes" do
      menu_item = build(:menu_item, restaurant: restaurant)
      expect(menu_item).to be_valid
    end

    it "enforces name uniqueness scoped to restaurant" do
      restaurant = create(:restaurant)
      create(:menu_item, name: "Burger", restaurant: restaurant)

      duplicate = build(:menu_item, name: "Burger", restaurant: restaurant)
      expect(duplicate).not_to be_valid
    end
  end
end
