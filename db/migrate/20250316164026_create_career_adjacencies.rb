class CreateCareerAdjacencies < ActiveRecord::Migration[7.0]
  def change
    create_table :career_adjacencies do |t|
      t.references :career_type, null: false, foreign_key: { to_table: :career_types }
      t.references :adjacent, null: false, foreign_key: { to_table: :career_types }

      t.index :adjacent_id
      t.index :career_type_id
    end
  end
end