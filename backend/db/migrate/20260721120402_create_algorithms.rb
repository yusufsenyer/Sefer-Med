class CreateAlgorithms < ActiveRecord::Migration[8.1]
  def change
    create_table :algorithms do |t|
      t.references :analysis, null: false, foreign_key: true
      t.string :name
      t.string :mentioned_as

      t.timestamps
    end
  end
end
