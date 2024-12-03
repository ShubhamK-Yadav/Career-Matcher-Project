class AddLikesAndDislikesToQuestions < ActiveRecord::Migration[7.0]
  def change
    add_column :questions, :likes, :integer
    add_column :questions, :dislikes, :integer
  end
end
