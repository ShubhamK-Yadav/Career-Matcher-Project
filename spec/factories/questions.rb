# frozen_string_literal: true

# == Schema Information
#
# Table name: questions
#
#  id         :bigint           not null, primary key
#  archived   :boolean
#  content    :text
#  email      :string
#  status     :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
FactoryBot.define do
  factory :question do
    content { 'MyText' }
    email { 'MyString' }
    status { 'MyString' }
  end
end
