class CreatePlans < ActiveRecord::Migration[7.0]
  def change
    create_table :plans do |t|
      t.string :name
      t.integer :cost_per_month
      t.integer :max_users

      t.timestamps
    end
  end
end
