class CreateJobQualifications < ActiveRecord::Migration[7.0]
  def change
    create_join_table :jobs, :qualifications, table_name: :job_qualifications do |t|
      t.primary_key :id
      t.integer :min_grade, null: true
      t.boolean :optional

      t.index [:job_id, :qualification_id], unique: true
      t.index :min_grade
      t.index :optional
      t.index :job_id
      t.index :qualification_id
    end
  end
end 