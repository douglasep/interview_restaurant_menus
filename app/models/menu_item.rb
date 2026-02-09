# MenuItem is unique per restaurant by name.
# It represents a distinct dish that a restaurant offers, which can be included on multiple menus at different prices.
class MenuItem < ApplicationRecord
  belongs_to :restaurant

  has_many :menu_entries, dependent: :destroy
  has_many :menus, through: :menu_entries

  validates :name, presence: true, uniqueness: { scope: :restaurant_id }

  scope :with_menu_price, -> {
    joins(:menu_entries)
      .select(
        :id,
        :name,
        "menu_entries.price AS price"
    )
  }
end
