class AddIdToCareerQualifcations < ActiveRecord::Migration[7.0]
  def change
    add_column :career_qualifications, :id, :primary_key
  end
end
