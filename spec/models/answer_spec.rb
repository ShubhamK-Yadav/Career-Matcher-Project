# frozen_string_literal: true

# == Schema Information
#
# Table name: answers
#
#  id          :bigint           not null, primary key
#  content     :text
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  question_id :bigint           not null
#
# Indexes
#
#  index_answers_on_question_id  (question_id)
#
# Foreign Keys
#
#  fk_rails_...  (question_id => questions.id)
#
require 'rails_helper'

RSpec.describe Answer, type: :model do # rubocop:disable Metrics/BlockLength
  before do
    @email = '123@email.com'
    @content = 'Test Question Content'
    @new_question = Question.create!(content: @content, email: @email)

    @a_content = 'Test Answer Content'
  end

  after do
    Answer.delete_all
    Question.delete_all
  end

  it 'create answer' do
    @new_answer = Answer.create!(content: @a_content, question: @new_question)
    expect(Answer.all.count).to_not eq 0

    saved = Answer.where(id: @new_answer.id).first
    expect(saved).to_not eq nil

    expect(saved.content).to eq @a_content
  end

  it 'edit answer' do
    @new_answer = Answer.create!(content: @a_content, question: @new_question)

    saved = Answer.where(id: @new_answer.id).first
    expect(saved.content).to eq @a_content

    new_content = 'Test New Answer Content'
    saved.content = new_content
    saved.save

    new_saved = Answer.where(id: @new_answer.id).first
    expect(new_saved.content).to eq new_content
  end

  it 'delete answer' do
    @new_answer = Answer.create!(content: @a_content, question: @new_question)

    saved = Answer.where(id: @new_answer.id).first
    expect(saved).to_not eq nil
    saved.destroy

    saved = Answer.where(id: @new_answer.id).first
    expect(saved).to eq nil
  end
end
