# frozen_string_literal: true

# == Schema Information
#
# Table name: reviews
#
#  id         :bigint           not null, primary key
#  archived   :boolean
#  content    :text
#  dislikes   :integer
#  likes      :integer
#  name       :string
#  stars      :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
FactoryBot.define do
  factory :review do
    content { 'MyText' }
    name { 'MyString' }
    stars { 1 }
    likes { 1 }
    dislikes { 1 }
    archived { false }
  end
end
