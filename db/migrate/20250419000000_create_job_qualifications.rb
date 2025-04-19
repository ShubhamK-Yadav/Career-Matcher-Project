class CreateJobQualifications < ActiveRecord::Migration[7.0]
  def change
    create_join_table :job, :qualification, table_name: :job_qualifications do |t|
      t.bigint :id, primary_key: true, first: true
      t.integer :min_grade, null: true
      t.boolean :optional

      t.index [:job_id, :qualification_id], unique: true
      t.index :min_grade
      t.index :optional
      t.index :job_id, unique: false
      t.index :qualification_id, unique: false
    end
  end
end 