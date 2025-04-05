class CreateCareerAdjacencies < ActiveRecord::Migration[7.0]
  def change
    create_table :career_adjacencies do |t|
      t.references :career, null: false, foreign_key: { to_table: :careers }
      t.references :adjacent, null: false, foreign_key: { to_table: :careers }

      t.timestamps
    end
  end
end
