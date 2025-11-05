class CreateRiskPredictions < ActiveRecord::Migration[8.1]
  def change
    create_table :risk_predictions do |t|
      t.references :user, null: false, foreign_key: true
      t.float :risk_score
      t.json :features
      t.string :model_version
      t.string :actual_outcome

      t.timestamps
    end
  end
end
