class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.string :order_number, null: false
      t.string :customer_name, null: false
      t.string :email, null: false
      t.string :shipping_address, null: false
      t.string :billing_address
      t.string :payment_method, null: false
      t.string :status, null: false, default: "Feldolgozás alatt"
      t.text :note

      t.timestamps
    end

    add_index :orders, :order_number, unique: true
  end
end
