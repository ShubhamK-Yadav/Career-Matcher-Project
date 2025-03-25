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
class InterviewQuestion < ApplicationRecord
  def self.random_question_in_field(field)
    puts "InterviewQuestion::random_question_in_field #{field}"
    unless field.eql?('') || field.nil?
      l = InterviewQuestion.where('field like ?',
                                  "%#{InterviewQuestion.sanitize_sql_like(field)}%")
    end
    l = InterviewQuestion.where(field: '') if l.blank?
    l.sample
  end

  def self.all_fields
    InterviewQuestion.distinct.pluck(:field)
  end
end
