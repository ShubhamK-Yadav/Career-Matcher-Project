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
    unless field.eql?('')
      l = InterviewQuestion.where('field like ?', "%#{InterviewQuestion.sanitize_sql_like(params[:title])}%")
    end
    l = InterviewQuestion.where(field: '') if l.blank?
    l.sample
  end
end
