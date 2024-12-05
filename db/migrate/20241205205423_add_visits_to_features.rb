class AddVisitsToFeatures < ActiveRecord::Migration[7.0]
  def change
    add_column :features, :visits, :integer, :default => 0
  end
end
