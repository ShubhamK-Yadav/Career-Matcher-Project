class CreateJobSfiaSkills < ActiveRecord::Migration[7.0]
  def change
    create_join_table :jobs, :sfia_skills, table_name: :job_sfia_skills do |t|
      t.bigint :id, primary_key: true, first: true
      t.integer :sfia_level
      t.index :id, unique: true
      t.index [:job_id, :sfia_skill_id], unique: true
      t.index :job_id, unique: false
      t.index :sfia_skill_id, unique: false
      t.timestamps
    end
  end
end
