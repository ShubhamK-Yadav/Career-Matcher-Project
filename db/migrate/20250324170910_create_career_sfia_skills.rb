class CreateCareerSfiaSkills < ActiveRecord::Migration[7.0]
  def change
    create_join_table :career, :sfia_skill, table_name: :career_sfia_skills do |t|
      t.bigint :id, primary_key: true, first: true
      t.integer :sfia_level
      t.index [:career_id, :sfia_skill_id], unique: true
      t.index :sfia_level
      t.index :career_id, unique: false
      t.index :sfia_skill_id, unique: false
    end
  end
end
