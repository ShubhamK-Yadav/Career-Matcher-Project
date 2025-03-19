# frozen_string_literal: true

# == Schema Information
#
# Table name: industries
#
#  id         :bigint           not null, primary key
#  name       :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_industries_on_name  (name) UNIQUE
#
FactoryBot.define do
  factory :industry do
    sequence(:name) { |n| "Industry #{n}" }
  end

  factory :software_engineering_industry, class: 'Industry' do
    name { 'Software Engineering' }
  end

  factory :researcher_industry, class: 'Industry' do
    name { 'Researcher' }
  end
end
