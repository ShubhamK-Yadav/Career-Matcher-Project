class RemoveJobCountFromCareers < ActiveRecord::Migration[7.0]
  def change
    remove_column :careers, :job_count, :integer
  end
end
