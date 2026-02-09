require "rails_helper"

RSpec.describe MenuEntry, type: :model do
  let(:menu) { create(:menu) }
  let(:menu_item) { create(:menu_item, restaurant: menu.restaurant) }
  subject { build(:menu_entry, menu: menu, menu_item: menu_item) }

  describe "associations" do
    it { should belong_to(:menu) }
    it { should belong_to(:menu_item) }
  end

  describe "validations" do
    it { should validate_uniqueness_of(:menu_item_id).scoped_to(:menu_id) }
    it { should validate_presence_of(:price) }
    it { should validate_numericality_of(:price).is_greater_than_or_equal_to(0) }

    it "is valid with a positive price" do
      entry = build(:menu_entry, menu: menu, menu_item: menu_item, price: 12.99)
      expect(entry).to be_valid
    end

    it "rejects a negative price" do
      entry = build(:menu_entry, menu: menu, menu_item: menu_item, price: -1.00)
      expect(entry).not_to be_valid
    end

    it "requires a price" do
      entry = build(:menu_entry, menu: menu, menu_item: menu_item, price: nil)
      expect(entry).not_to be_valid
    end

    it "allows a zero price" do
      entry = build(:menu_entry, menu: menu, menu_item: menu_item, price: 0)
      expect(entry).to be_valid
    end

    it "prevents duplicate menu items on the same menu" do
      create(:menu_entry, menu: menu, menu_item: menu_item)
      duplicate = build(:menu_entry, menu: menu, menu_item: menu_item)

      expect(duplicate).not_to be_valid
    end
  end
end
