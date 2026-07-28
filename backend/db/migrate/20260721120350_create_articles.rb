class CreateArticles < ActiveRecord::Migration[8.1]
  def change
    create_table :articles do |t|
      t.string :filename
      t.string :file_type
      t.integer :file_size

      t.timestamps
    end
  end
end
