class CreateDatasets < ActiveRecord::Migration[8.1]
  def change
    create_table :datasets do |t|
      t.references :analysis, foreign_key: true, null: true
      t.references :synthetic_dataset_session, foreign_key: true, null: true
      t.string :source_type, null: false
      t.integer :total_rows
      t.integer :total_columns
      t.string :target_column
      t.float :class_imbalance_ratio
      t.string :status, null: false, default: "pending"
      t.jsonb :raw_metadata, default: {}

      t.timestamps
    end
  end
end
