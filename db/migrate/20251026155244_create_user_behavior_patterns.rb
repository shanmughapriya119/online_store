class CreateUserBehaviorPatterns < ActiveRecord::Migration[8.1]
  def change
    create_table :user_behavior_patterns do |t|
      t.references :user, null: false, foreign_key: true
      t.float :avg_browsing_speed
      t.float :avg_cart_value
      t.integer :common_login_hour
      t.json :typical_behavior
      t.datetime :last_updated

      t.timestamps
    end
  end
end
