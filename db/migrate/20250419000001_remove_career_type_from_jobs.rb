class RemoveCareerTypeFromJobs < ActiveRecord::Migration[7.0]
  def change
    remove_reference :jobs, :career_type, null: false, foreign_key: true
  end
end 