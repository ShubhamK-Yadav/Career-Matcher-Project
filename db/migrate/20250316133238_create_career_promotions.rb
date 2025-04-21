class CreateCareerPromotions < ActiveRecord::Migration[7.0]
  def change
    # Promotions only make sense for switching between career types (like software engineer to project manager, as otherwise levels in careers and career types would be enough, so this creates additional traversal between career types)
    create_table :career_promotions do |t|
      t.references :career, null: false, foreign_key: { to_table: :careers }
      t.references :successor, null: false, foreign_key: { to_table: :careers }

      t.timestamps
    end
  end
end
