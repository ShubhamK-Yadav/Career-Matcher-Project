class AddIdToCareerSfiaSkills < ActiveRecord::Migration[7.0]
  def change
    add_column :career_sfia_skills, :id, :primary_key
  end
end
