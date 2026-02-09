require "rails_helper"

RSpec.describe MenuEntry, type: :model do
  describe "associations" do
    it { should belong_to(:menu) }
    it { should belong_to(:menu_item) }
  end

  describe "validations" do
    it "prevents duplicate menu items on the same menu" do
      menu = create(:menu)
      item = create(:menu_item, restaurant: menu.restaurant)

      create(:menu_entry, menu: menu, menu_item: item)
      duplicate = build(:menu_entry, menu: menu, menu_item: item)

      expect(duplicate).not_to be_valid
    end
  end
end
