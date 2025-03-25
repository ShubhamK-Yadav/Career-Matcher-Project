class CreateSfiaSkills < ActiveRecord::Migration[7.0]
  def change
    create_table :sfia_skills do |t|
      t.string :title
      t.string :acronym
      t.text :description
      t.string :link
    end
    add_index :sfia_skills, :title
    add_index :sfia_skills, :acronym
  end
end
