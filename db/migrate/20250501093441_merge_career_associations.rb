class MergeCareerAssociations < ActiveRecord::Migration[7.0]
  def change
    # Add the new career_id column
    add_reference :users, :career, foreign_key: { to_table: :careers }, null: true

    # Copy data from current_career to career
    User.where.not(current_career_id: nil).find_each do |user|
      user.update(career_id: user.current_career_id)
    end

    # Remove the current_career column
    remove_reference :users, :current_career, foreign_key: { to_table: :careers }
  end
end
