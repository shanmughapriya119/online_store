class CreateMfaTokens < ActiveRecord::Migration[8.1]
  def change
    create_table :mfa_tokens do |t|
      t.references :user, null: false, foreign_key: true
      t.string :code
      t.datetime :expires_at
      t.boolean :used

      t.timestamps
    end
  end
end
