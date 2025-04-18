class AddCareerRefsToUsers < ActiveRecord::Migration[7.0]
  def change
    add_reference :users, :current_career, foreign_key: { to_table: :careers }, null: true
    add_reference :users, :career_goal, foreign_key: { to_table: :careers }, null: true
  end
end
