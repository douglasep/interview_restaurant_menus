class AssociateMenusAndMenuItemsToRestaurants < ActiveRecord::Migration[8.1]
  def up
    add_reference :menus, :restaurant, foreign_key: true
    add_reference :menu_items, :restaurant, foreign_key: true

    # Associate existing menus and menu items to a default restaurant
    default_restaurant = Restaurant.first_or_create!(name: "Default Restaurant")

    Menu.update_all(restaurant_id: default_restaurant.id)
    MenuItem.update_all(restaurant_id: default_restaurant.id)

    change_column_null :menus, :restaurant_id, false
    change_column_null :menu_items, :restaurant_id, false
  end

  def down
    remove_reference :menu_items, :restaurant
    remove_reference :menus, :restaurant
  end
end
