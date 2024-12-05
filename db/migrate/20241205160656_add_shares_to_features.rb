class AddSharesToFeatures < ActiveRecord::Migration[7.0]
  def change
    add_column :features, :shares, :integer, :default => 0
  end
end
