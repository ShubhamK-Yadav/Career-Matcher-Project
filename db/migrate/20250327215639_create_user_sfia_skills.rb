class CreateUserSfiaSkills < ActiveRecord::Migration[7.0]
  def change
    create_table :user_sfia_skills do |t|
      t.references :user, null: false, foreign_key: true
      t.references :sfia_skill, null: false, foreign_key: true

      t.timestamps
    end

    add_index :user_sfia_skills, [:user_id, :sfia_skill_id], unique: true
  end
end
