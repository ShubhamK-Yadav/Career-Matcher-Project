# frozen_string_literal: true

# == Schema Information
#
# Table name: questions
#
#  id         :bigint           not null, primary key
#  archived   :boolean
#  content    :text
#  dislikes   :integer
#  email      :string
#  likes      :integer
#  stars      :integer
#  status     :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class Question < ApplicationRecord
  has_one :answer, dependent: :destroy
  validates :content, :email, presence: true
end
