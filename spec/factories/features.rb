# frozen_string_literal: true

# == Schema Information
#
# Table name: features
#
#  id          :bigint           not null, primary key
#  description :string
#  name        :string
#  shares      :integer          default(0)
#  visits      :integer          default(0)
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
FactoryBot.define do
  factory :feature do
    name { 'Test Feature' }
    description { 'Test Feature Description' }
    shares { 0 }
    visits { 0 }
  end
end
