class CreateCareerPromotions < ActiveRecord::Migration[7.0]
  def change
    create_table :career_promotions do |t|
      t.references :career, null: false, foreign_key: { to_table: :careers }
      t.references :successor, null: false, foreign_key: { to_table: :careers }

      t.timestamps
    end
  end
end
