class AddIndustryToCareers < ActiveRecord::Migration[7.0]
  def change
    remove_column :careers, :industry, :string  # Remove old industry column
    add_reference :careers, :industry, null: false, foreign_key: true
  end
end
