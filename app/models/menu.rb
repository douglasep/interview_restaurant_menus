# Menu represents a collection of menu items offered by a restaurant, such as "Lunch Menu" or "Dinner Menu".
class Menu < ApplicationRecord
  belongs_to :restaurant

  has_many :menu_entries, dependent: :destroy
  has_many :menu_items, through: :menu_entries

  validates :name, presence: true, uniqueness: { scope: :restaurant_id }
end
