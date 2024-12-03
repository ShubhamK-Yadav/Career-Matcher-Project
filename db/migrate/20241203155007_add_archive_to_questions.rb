class AddArchiveToQuestions < ActiveRecord::Migration[7.0]
  def change
    add_column :questions, :archived, :boolean
  end
end
