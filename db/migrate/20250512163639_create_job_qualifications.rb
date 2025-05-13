class CreateJobQualifications < ActiveRecord::Migration[7.0]
  def change
    create_table :job_qualifications do |t|
      t.integer :grade_format
      t.integer :min_grade
      t.boolean :optional
      t.references :job, null: false, foreign_key: true
      t.references :qualification, null: false, foreign_key: true

      t.timestamps
    end
  end
end
