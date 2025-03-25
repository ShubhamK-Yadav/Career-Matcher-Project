class AddSkillLevelToJobSfiaSkill < ActiveRecord::Migration[7.0]
  def change
    add_column :job_sfia_skills, :sfia_level, :integer 
  end
end
