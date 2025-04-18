class CreateCareerQualifications < ActiveRecord::Migration[7.0]
  def change
    create_join_table :career, :qualification, table_name: :career_qualifications do |t|
      t.bigint :id, primary_key: true, first: true
      t.integer :min_grade, null: true
      t.boolean :optional

      t.index [:career_id, :qualification_id], unique: true
      t.index :min_grade
      t.index :optional
      t.index :career_id, unique: false
      t.index :qualification_id, unique: false
    end
  end
end
