# frozen_string_literal: true

# == Schema Information
#
# Table name: mock_interviews
#
#  id         :bigint           not null, primary key
#  question   :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :bigint           not null
#
# Indexes
#
#  index_mock_interviews_on_user_id  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
class MockInterview < ApplicationRecord
  belongs_to :user
  has_many :mock_replies, dependent: :destroy
  has_many :users, through: :mock_replies

  validates :question, presence: true
end
