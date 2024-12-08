class AddDiscountToPlans < ActiveRecord::Migration[7.0]
  def change
    add_column :plans, :discount, :integer
  end
end
