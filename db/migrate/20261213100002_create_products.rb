class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.string :name, null: false
      t.string :style, null: false
      t.decimal :abv, precision: 4, scale: 1, null: false
      t.integer :ibu, null: false
      t.integer :price, null: false

      t.timestamps
    end
  end
end
