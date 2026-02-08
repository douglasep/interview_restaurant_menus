class CreateMenus < ActiveRecord::Migration[8.1]
  def change
    create_table :menus do |t|
      t.timestamps

      t.string :name, null: false
    end
  end
end
