class CreateCareerAdjacencies < ActiveRecord::Migration[7.0]
  def change
    create_table :career_adjacencies do |t|
      t.references :career_type, null: false, foreign_key: { to_table: :career_types }
      t.references :adjacent, null: false, foreign_key: { to_table: :career_types }
      t.timestamps
    end

    add_index :career_adjacencies, [:career_type_id, :adjacent_id], unique: true
  end
end
