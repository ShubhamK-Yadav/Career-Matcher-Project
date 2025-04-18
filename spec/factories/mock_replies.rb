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
#  index_mock_replies_on_mock_interview_id  (mock_interview_id)
#  index_mock_replies_on_user_id            (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (mock_interview_id => mock_interviews.id)
#  fk_rails_...  (user_id => users.id)
#
FactoryBot.define do
  factory :mock_reply do
    content { 'MyText' }
    mock_interview { nil }
    user { nil }
  end
end
