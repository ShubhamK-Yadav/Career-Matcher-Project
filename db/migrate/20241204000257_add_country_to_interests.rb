class AddCountryToInterests < ActiveRecord::Migration[7.0]
  def change
    add_column :interests, :country, :string
  end
end
