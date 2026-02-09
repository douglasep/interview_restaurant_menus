class CreateMenuEntries < ActiveRecord::Migration[8.1]
  def change
    create_table :menu_entries do |t|
      t.references :menu, null: false, foreign_key: true
      t.references :menu_item, null: false, foreign_key: true

      t.timestamps
    end

    add_index :menu_entries, [ :menu_id, :menu_item_id ], unique: true

    # Backfill existing menu items data into menu entries
    MenuItem.find_each do |menu_item|
      if menu_item.menu_id.present?
        MenuEntry.find_or_create_by!(
          menu_id: menu_item.menu_id,
          menu_item_id: menu_item.id
        )
      end
    end

    remove_reference :menu_items, :menu, foreign_key: true
  end
end
