# frozen_string_literal: true

require "rails_helper"

RSpec.describe Restaurant, type: :model do
  describe "associations" do
    it { should have_many(:menus).dependent(:destroy) }
    it { should have_many(:menu_items).dependent(:destroy) }
  end

  describe "validations" do
    it { should validate_presence_of(:name) }

    it "enforces name uniqueness" do
      create(:restaurant, name: "Unique Name")
      duplicate = build(:restaurant, name: "Unique Name")
      expect(duplicate).not_to be_valid
    end
  end
end
