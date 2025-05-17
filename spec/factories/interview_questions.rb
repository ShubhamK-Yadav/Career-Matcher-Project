# frozen_string_literal: true

# == Schema Information
#
# Table name: interview_questions
#
#  id         :bigint           not null, primary key
#  answer     :text
#  content    :text
#  field      :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
FactoryBot.define do
  factory :interview_question do
    content { 'Q1' }
    answer { 'A1' }
    field { 'Programming' }
  end
end
