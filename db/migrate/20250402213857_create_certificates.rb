class CreateCertificates < ActiveRecord::Migration[7.0]
  def change
    create_table :certificates do |t|
      t.string :name
      t.text :related_areas
      t.string :category
      t.string :external_link
      t.text :description
      t.text :guide

      t.timestamps
    end
  end
end
