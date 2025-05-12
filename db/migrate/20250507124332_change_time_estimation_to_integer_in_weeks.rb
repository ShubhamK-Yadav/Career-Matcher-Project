class ChangeTimeEstimationToIntegerInWeeks < ActiveRecord::Migration[6.0]
  def change
    change_column :sfia_skills, :time_estimation, :integer, using: 'time_estimation::integer'
    rename_column :sfia_skills, :time_estimation, :time_estimation_in_weeks
  end
end
