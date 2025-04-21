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

  # Common industries based on seed data
  factory :technology_industry, class: 'Industry' do
    name { 'Technology' }
  end

  factory :healthcare_industry, class: 'Industry' do
    name { 'Healthcare' }
  end

  factory :finance_industry, class: 'Industry' do
    name { 'Finance & Banking' }
  end

  factory :education_industry, class: 'Industry' do
    name { 'Education' }
  end

  factory :government_industry, class: 'Industry' do
    name { 'Government' }
  end

  factory :research_industry, class: 'Industry' do
    name { 'Research' }
  end

  factory :manufacturing_industry, class: 'Industry' do
    name { 'Manufacturing' }
  end

  factory :retail_industry, class: 'Industry' do
    name { 'Retail' }
  end

  factory :telecommunications_industry, class: 'Industry' do
    name { 'Telecommunications' }
  end

  factory :energy_industry, class: 'Industry' do
    name { 'Energy & Utilities' }
  end
end
