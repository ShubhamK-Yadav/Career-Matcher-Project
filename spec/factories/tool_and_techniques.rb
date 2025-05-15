# frozen_string_literal: true

# == Schema Information
#
# Table name: tool_and_techniques
#
#  id          :bigint           not null, primary key
#  category    :string
#  description :text
#  name        :string
#  url         :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
FactoryBot.define do
  factory :tool_and_technique do
    name { 'MyString' }
    description { 'MyText' }
    url { 'MyString' }
    category { 'MyString' }
  end
end
