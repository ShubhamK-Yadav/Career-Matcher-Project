class AddLevelToCareers < ActiveRecord::Migration[7.0]
  def change
    add_column :careers, :level, :integer
    add_index :careers, :level
  end
end
