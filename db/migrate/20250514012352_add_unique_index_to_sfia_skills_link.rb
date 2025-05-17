class AddUniqueIndexToSfiaSkillsLink < ActiveRecord::Migration[7.0]
  def change
    add_index :sfia_skills, :link, unique: true
  end
end
