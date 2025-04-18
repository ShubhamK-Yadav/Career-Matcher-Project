class CreateJoinTableFeaturesPlans < ActiveRecord::Migration[7.0]
  def change
    create_join_table :features, :plans do |t|
      t.bigint :id, primary_key: true, first: true
      t.index [:feature_id, :plan_id]
      t.index [:plan_id, :feature_id]
    end
  end
end
