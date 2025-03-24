class CreateCareerQualifications < ActiveRecord::Migration[7.0]
  def change
    create_table :career_qualifications do |t|
      t.references :career, null: false, foreign_key: true
      t.references :qualification, null: false, foreign_key: true
      t.boolean :optional
    end
    add_index :career_qualifications, [:career_id, :qualification_id], unique: true
    add_index :career_qualifications, :optional
  end
end
