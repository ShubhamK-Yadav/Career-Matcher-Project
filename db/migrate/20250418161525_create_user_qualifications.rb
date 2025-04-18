class CreateUserQualifications < ActiveRecord::Migration[7.0]
  def change
    create_join_table :user, :qualification, table_name: :user_qualifications do |t|
      t.bigint :id, primary_key: true, first: true
      t.integer :grade, null: true # This can then be an enum or an outright value, 1 for pass, 2 for third, 3 for 2:2, 4 for 2:1, 5 for first or if grade format is gcse then 1-9, or old school grades A*-U  (Can be null if only possessing the qualification is required)

      t.index [:user_id, :qualification_id], unique: true
      t.index :grade # Allows sorting and searching by grade
      t.index :user_id, unique: false
      t.index :qualification_id, unique: false
    end
  end
end
