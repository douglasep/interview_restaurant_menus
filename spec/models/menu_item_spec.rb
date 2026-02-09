require 'rails_helper'

RSpec.describe MenuItem, type: :model do
  let(:menu) { create(:menu) }
  subject { build(:menu_item, menu: menu) }

  describe "associations" do
    it { should belong_to(:restaurant) }
    it { should belong_to(:menu) }

    it "requires a menu" do
      menu_item = build(:menu_item, menu: nil)
      expect(menu_item).not_to be_valid
    end
  end

  describe "validations" do
    it { should validate_presence_of(:name) }
    it { should validate_numericality_of(:price).is_greater_than_or_equal_to(0) }

    it "is valid with valid attributes" do
      menu_item = build(:menu_item, menu: menu)
      expect(menu_item).to be_valid
    end
  end
end
