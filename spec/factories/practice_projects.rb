# frozen_string_literal: true

# == Schema Information
#
# Table name: practice_projects
#
#  id          :bigint           not null, primary key
#  description :string
#  name        :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
FactoryBot.define do
  factory :practice_project do
    name { 'test name' }
    description { 'test description' }
  end
end
