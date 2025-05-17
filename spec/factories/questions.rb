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
FactoryBot.define do
  factory :question do
    content { 'Test Question' }
    email { 'SomeDude@sheffield.ac.uk' }
    status { 'MyString' }
    archived { false }
    dislikes { 0 }
    likes { 0 }
    stars { 5 }
  end
end
