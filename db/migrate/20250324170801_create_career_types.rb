class CreateCareerTypes < ActiveRecord::Migration[7.0]
  def change
    create_table :career_types do |t|
      t.string :title
      t.text :description
    end
    add_index :career_types, :title, unique: true
  end
end
