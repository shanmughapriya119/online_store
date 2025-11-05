class CreateUserSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :user_sessions do |t|
      t.references :user, null: false, foreign_key: true
      t.string :session_token
      t.string :ip_address
      t.string :user_agent
      t.string :location
      t.string :device_fingerprint
      t.datetime :login_at
      t.datetime :last_activity_at
      t.boolean :suspicious
      t.json :behavioral_metrics

      t.timestamps
    end
  end
end
