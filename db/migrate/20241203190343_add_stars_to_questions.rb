class AddStarsToQuestions < ActiveRecord::Migration[7.0]
  def change
    add_column :questions, :stars, :integer
  end
end
