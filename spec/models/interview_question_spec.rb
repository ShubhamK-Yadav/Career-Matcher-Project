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
require 'rails_helper'

RSpec.describe InterviewQuestion, type: :model do
  # pending "add some examples to (or delete) #{__FILE__}"
end
