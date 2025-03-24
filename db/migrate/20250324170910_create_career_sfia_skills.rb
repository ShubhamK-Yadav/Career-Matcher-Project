class CreateCareerSfiaSkills < ActiveRecord::Migration[7.0]
  def change
    create_table :career_sfia_skills do |t|
      t.references :career, null: false, foreign_key: true
      t.references :sfia_skill, null: false, foreign_key: true
      t.integer :sfia_level
    end
    add_index :career_sfia_skills, [:career_id, :sfia_skill_id], unique: true
    add_index :career_sfia_skills, :sfia_level
  end
end
