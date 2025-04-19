class AddCareerToJobs < ActiveRecord::Migration[7.0]
  def change
    add_reference :jobs, :career, null: false, foreign_key: true
  end
end
