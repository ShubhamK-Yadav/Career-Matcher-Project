# frozen_string_literal: true

# == Schema Information
#
# Table name: questions
#
#  id         :bigint           not null, primary key
#  archived   :boolean
#  content    :text
#  dislikes   :integer
#  content      :string
#  likes      :integer
#  stars      :integer
#  status     :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
require 'rails_helper'

RSpec.describe Question, type: :model do # rubocop:disable Metrics/BlockLength
  before do
    @email = '123@email.com'
    @content = 'Test Question Content'
  end

  after do
    Question.delete_all
  end

  it 'create question' do
    @new_question = Question.create!(content: @content, email: @email)
    expect(Question.all.count).to_not eq 0

    saved = Question.where(id: @new_question.id).first
    expect(saved).to_not eq nil

    expect(saved.content).to eq @content
  end

  it 'edit question' do
    @new_question = Question.create!(content: @content, email: @email)
    expect(Question.all.count).to_not eq 0

    saved = Question.where(id: @new_question.id).first
    expect(saved.content).to eq @content

    new_content = 'Test New Question Content'
    @new_question.content = new_content
    @new_question.save

    new_saved = Question.where(id: @new_question.id).first
    expect(new_saved.content).to eq new_content
  end

  it 'delete question' do
    @new_question = Question.create!(content: @content, email: @email)

    saved = Question.where(id: @new_question.id).first
    expect(saved).to_not eq nil
    saved.destroy
    saved = Question.where(id: @new_question.id).first
    expect(saved).to eq nil
  end
end
