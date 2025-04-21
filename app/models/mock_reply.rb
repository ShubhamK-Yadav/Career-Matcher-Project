# frozen_string_literal: true

# == Schema Information
#
# Table name: mock_replies
#
#  id                :bigint           not null, primary key
#  content           :text
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  mock_interview_id :bigint           not null
#  user_id           :bigint           not null
#
# Indexes
#
#  index_mock_replies_on_id                 (id) UNIQUE
#  index_mock_replies_on_mock_interview_id  (mock_interview_id)
#  index_mock_replies_on_user_id            (user_id)
#
class MockReply < ApplicationRecord
  belongs_to :mock_interview
  belongs_to :user

  validates :content, presence: true
end
