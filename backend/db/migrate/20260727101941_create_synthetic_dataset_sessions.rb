class CreateSyntheticDatasetSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :synthetic_dataset_sessions do |t|
      t.string :status, null: false, default: "active"
      t.jsonb :generated_dataset_schema, default: {}

      t.timestamps
    end
  end
end
