class AddJobCountToCareers < ActiveRecord::Migration[7.0]
  def change
    add_column :careers, :job_count, :integer
  end
end
