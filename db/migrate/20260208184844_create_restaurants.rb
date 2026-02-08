class CreateRestaurants < ActiveRecord::Migration[8.1]
  def change
    create_table :restaurants do |t|
      t.timestamps

      t.string :name, null: false
    end
  end
end
