class CreateMenuItems < ActiveRecord::Migration[8.1]
  def change
    create_table :menu_items do |t|
      t.timestamps

      t.string :name, null: false
      t.decimal :price, null: false, precision: 10, scale: 2
      t.references :menu, null: false, foreign_key: true
    end
  end
end
