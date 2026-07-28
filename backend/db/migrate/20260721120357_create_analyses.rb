class CreateAnalyses < ActiveRecord::Migration[8.1]
  def change
    create_table :analyses do |t|
      t.references :article, null: false, foreign_key: true
      t.boolean :has_dataset
      t.string :dataset_type
      t.text :dataset_description
      t.string :confidence
      t.text :raw_summary
      t.string :status

      t.timestamps
    end
  end
end
