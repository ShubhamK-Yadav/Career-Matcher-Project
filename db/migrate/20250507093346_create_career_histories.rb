class CreateCareerHistories < ActiveRecord::Migration[7.0]
  def change
    create_table :career_histories do |t|
      t.references :user, null: false, foreign_key: true
      t.references :career, null: false, foreign_key: true
      t.datetime :changed_at

      t.timestamps
    end
  end
end
