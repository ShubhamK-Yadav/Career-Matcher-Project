class CreatePracticeProjectSfiaSkills < ActiveRecord::Migration[7.0]
  def change
    create_table :practice_project_sfia_skills do |t|
      t.references :practice_project, null: false, foreign_key: true
      t.references :sfia_skill, null: false, foreign_key: true

      t.timestamps
    end
  end
end
