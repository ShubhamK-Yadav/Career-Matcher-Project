class CreateJobs < ActiveRecord::Migration[7.0]
  def change
    create_table :jobs do |t|
      t.string :title
      t.text :description
      t.references :industry, null: false, foreign_key: true
      t.references :career_type, null: false, foreign_key: true

      t.timestamps
    end
  end
end
