class AddJourneyToInterest < ActiveRecord::Migration[7.0]
  def change
    add_column :interests, :journey, :string, array: true
  end
end
