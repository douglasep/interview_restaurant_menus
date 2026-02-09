# MenuEntry represents the association between a menu and a distinct menu item(dish), including the price of that dish on that menu.
class MenuEntry < ApplicationRecord
  belongs_to :menu
  belongs_to :menu_item

  validates :menu_item_id, uniqueness: { scope: :menu_id }
  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0 }
end
