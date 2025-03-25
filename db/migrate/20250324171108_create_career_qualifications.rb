class CreateCareerQualifications < ActiveRecord::Migration[7.0]
  def change
    create_join_table :career, :qualification, table_name: :career_qualifications do |t|
      t.integer :grade_format, null: true # Enum for grade handling
      t.integer :min_grade, null: true # This can then be an enum or an outright value, 1 for pass, 2 for third, 3 for 2:2, 4 for 2:1, 5 for first or if grade format is gcse then 1-9, or old school grades A*-U  (Can be null if only possessing the qualification is required)
      t.boolean :optional

      t.index [:career_id, :qualification_id]
      t.index [:grade_format, :min_grade] # This allows direct searching with many types of grade formats existing
      t.index :min_grade # Allows sorting and searching by grade
      t.index :optional
    end
  end
end
