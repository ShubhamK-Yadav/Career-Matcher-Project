class RemoveIndustryFromCareers < ActiveRecord::Migration[7.0]
  def change
    remove_reference :careers, :industry
  end
end
