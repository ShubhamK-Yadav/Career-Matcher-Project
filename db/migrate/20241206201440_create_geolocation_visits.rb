class CreateGeolocationVisits < ActiveRecord::Migration[7.0]
  def change
    create_table :geolocation_visits do |t|
      t.string :country
      t.integer :visits

      t.timestamps
    end
  end
end
