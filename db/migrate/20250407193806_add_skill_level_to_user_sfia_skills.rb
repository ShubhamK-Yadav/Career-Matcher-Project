class AddSkillLevelToUserSfiaSkills < ActiveRecord::Migration[7.0]
  def change
    add_column :user_sfia_skills, :sfia_level, :integer
  end
end
