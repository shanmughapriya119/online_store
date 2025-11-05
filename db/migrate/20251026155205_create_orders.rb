class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.decimal :total_amount
      t.string :status
      t.string :shipping_address
      t.string :billing_address
      t.json :risk_data
      t.boolean :mfa_verified

      t.timestamps
    end
  end
end
