class CreateQualifications < ActiveRecord::Migration[7.0]
  def change
    create_table :qualifications do |t|
      t.string :title
      t.string :prefix
      t.text :description
      t.integer :education_level
    end
    add_index :qualifications, :title
    add_index :qualifications, :prefix
    add_index :qualifications, :education_level
  end
end
