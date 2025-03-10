class CreateInterviewQuestions < ActiveRecord::Migration[7.0]
  def change
    create_table :interview_questions do |t|
      t.text :content
      t.text :answer
      t.string :field
      t.timestamps
    end
  end
end
