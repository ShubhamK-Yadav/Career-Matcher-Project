class AddTimeEstimationToSfiaSkills < ActiveRecord::Migration[7.0]
  def change
    add_column :sfia_skills, :time_estimation, :string
  end
end
