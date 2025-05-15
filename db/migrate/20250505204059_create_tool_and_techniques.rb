class CreateToolAndTechniques < ActiveRecord::Migration[7.0]
  def change
    create_table :tool_and_techniques do |t|
      t.string :name
      t.text :description
      t.string :url
      t.string :category

      t.timestamps
    end
  end
end
