class CreatePracticeProjects < ActiveRecord::Migration[7.0]
  def change
    create_table :practice_projects do |t|
      t.string :name
      t.string :description
      t.timestamps
    end
  end
end
