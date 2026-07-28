class CreateSyntheticDatasetMessages < ActiveRecord::Migration[8.1]
  def change
    create_table :synthetic_dataset_messages do |t|
      t.references :synthetic_dataset_session, null: false, foreign_key: true
      t.string :role, null: false
      t.text :content, null: false

      t.timestamps
    end
  end
end
