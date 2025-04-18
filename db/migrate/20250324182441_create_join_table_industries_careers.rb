class CreateJoinTableIndustriesCareers < ActiveRecord::Migration[7.0]
  def change
    create_join_table :industries, :career_types, table_name: :industry_careers do |t|
      t.bigint :id, primary_key: true, first: true
      t.index [:industry_id, :career_type_id]
    end
  end
end
