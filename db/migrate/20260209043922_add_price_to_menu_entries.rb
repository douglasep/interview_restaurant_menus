class AddPriceToMenuEntries < ActiveRecord::Migration[8.1]
  def up
    add_column :menu_entries, :price, :decimal, precision: 10, scale: 2

    execute <<~SQL
      UPDATE menu_entries
      SET price = menu_items.price
      FROM menu_items
      WHERE menu_entries.menu_item_id = menu_items.id
    SQL

    change_column_null :menu_entries, :price, false
    remove_column :menu_items, :price
  end

  def down
    add_column :menu_items, :price, :decimal, precision: 10, scale: 2

    execute <<~SQL
      UPDATE menu_items
      SET price = (
        SELECT menu_entries.price
        FROM menu_entries
        WHERE menu_entries.menu_item_id = menu_items.id
        LIMIT 1
      )
    SQL

    change_column_null :menu_items, :price, false
    remove_column :menu_entries, :price
  end
end
