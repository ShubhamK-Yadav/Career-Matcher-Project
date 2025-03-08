class CreateCareers < ActiveRecord::Migration[7.0]
  def change
    create_table :careers do |t|
      t.string :name
      t.text :description
      t.string :industry
      t.integer :salary_upper
      t.integer :salary_lower

      t.timestamps
    end
  end
end
