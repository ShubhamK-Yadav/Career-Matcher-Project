class CreateCareerHopDistances < ActiveRecord::Migration[7.0]
  def change
    create_table :career_hop_distances do |t|
      t.references :career_a, null: false, foreign_key: { to_table: :careers }
      t.references :career_b, null: false, foreign_key: { to_table: :careers }
      t.integer :hop_distance, null: false
      
      t.timestamps
    end
    add_index :career_hop_distances, :hop_distance
    add_index :career_hop_distances, :career_a_id
    add_index :career_hop_distances, :career_b_id
    add_index :career_hop_distances, [:career_a_id, :career_b_id], unique: true
    add_index :career_hop_distances, [:career_b_id, :career_a_id], unique: true
  end
end 