# == Schema Information
#
# Table name: industry_careers
#
#  career_type_id :bigint           not null
#  industry_id    :bigint           not null
#
# Indexes
#
#  index_industry_careers_on_industry_id_and_career_type_id  (industry_id,career_type_id)
#
FactoryBot.define do
  factory :industry_career do
    association :industry
    association :career_type
  end

  # Tech industry career types
  factory :tech_software_career, class: 'IndustryCareer' do
    association :industry, factory: :technology_industry
    association :career_type, factory: :software_developer_type
  end

  factory :tech_data_science_career, class: 'IndustryCareer' do
    association :industry, factory: :technology_industry
    association :career_type, factory: :data_scientist_type
  end

  factory :tech_cybersecurity_career, class: 'IndustryCareer' do
    association :industry, factory: :technology_industry
    association :career_type, factory: :cybersecurity_type
  end

  # Finance industry career types
  factory :finance_software_career, class: 'IndustryCareer' do
    association :industry, factory: :finance_industry
    association :career_type, factory: :software_developer_type
  end

  factory :finance_data_science_career, class: 'IndustryCareer' do
    association :industry, factory: :finance_industry
    association :career_type, factory: :data_scientist_type
  end

  # Healthcare industry career types
  factory :healthcare_software_career, class: 'IndustryCareer' do
    association :industry, factory: :healthcare_industry
    association :career_type, factory: :software_developer_type
  end

  # Research industry career types
  factory :research_data_science_career, class: 'IndustryCareer' do
    association :industry, factory: :research_industry
    association :career_type, factory: :data_scientist_type
  end

  factory :research_scientist_career, class: 'IndustryCareer' do
    association :industry, factory: :research_industry
    association :career_type, factory: :research_scientist_type
  end
end