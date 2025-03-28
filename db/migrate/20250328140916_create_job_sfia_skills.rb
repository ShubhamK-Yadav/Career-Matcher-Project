class CreateJobSfiaSkills < ActiveRecord::Migration[7.0]
  def change
    create_table :job_sfia_skills do |t|
      t.references :job, null: false, foreign_key: true
      t.references :sfia_skill, null: false, foreign_key: true

      t.timestamps
    end

    add_index :job_sfia_skills, [:job_id, :sfia_skill_id], unique: true
  end
end
