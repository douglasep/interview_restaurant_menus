class MenuItem < ApplicationRecord
  belongs_to :restaurant

  has_many :menu_entries, dependent: :destroy
  has_many :menus, through: :menu_entries

  validates :name, presence: true, uniqueness: { scope: :restaurant_id }
  validates :price, numericality: { greater_than_or_equal_to: 0 }
end
