class CreateReviews < ActiveRecord::Migration[7.0]
  def change
    create_table :reviews do |t|
      t.text :content
      t.string :name
      t.integer :stars
      t.integer :likes
      t.integer :dislikes
      t.boolean :archived

      t.timestamps
    end
  end
end
