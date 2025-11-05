class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.string :name
      t.text :description
      t.decimal :price
      t.integer :stock_quantity
      t.string :image_url
      t.boolean :active
      t.json :metadata

      t.timestamps
    end
  end
end
