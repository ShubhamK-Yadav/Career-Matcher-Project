class CreateMockReplies < ActiveRecord::Migration[7.0]
  def change
    create_table :mock_replies do |t|
      t.text :content
      t.references :mock_interview, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
