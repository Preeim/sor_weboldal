class CreateRecipes < ActiveRecord::Migration[8.1]
  def change
    create_table :recipes do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.string :style, null: false
      t.integer :batch_size, default: 20
      t.string :og
      t.string :fg
      t.text :malts
      t.text :hops
      t.string :yeast
      t.text :additives
      t.string :mash_profile
      t.string :boil_time
      t.string :fermentation_temp
      t.text :description

      t.timestamps
    end
  end
end
