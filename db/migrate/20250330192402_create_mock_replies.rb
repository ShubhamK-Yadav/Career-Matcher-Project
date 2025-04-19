class CreateMockReplies < ActiveRecord::Migration[7.0]
  def change
    create_join_table :mock_interviews, :users, table_name: :mock_replies do |t|
      t.bigint :id, primary_key: true, first: true
      t.text :content
      t.index :id, unique: true
      t.index :mock_interview_id, unique: false
      t.index :user_id, unique: false
      t.timestamps
    end
  end
end
