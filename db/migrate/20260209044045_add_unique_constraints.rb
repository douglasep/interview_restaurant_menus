class AddUniqueConstraints < ActiveRecord::Migration[8.1]
  def change
    add_index :restaurants, :name, unique: true
    add_index :menus, [ :restaurant_id, :name ], unique: true
  end
end
