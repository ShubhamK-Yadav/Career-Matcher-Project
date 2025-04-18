# frozen_string_literal: true

# rubocop:disable Metrics/BlockLength

# == Schema Information
#
# Table name: career_qualifications
#
#  id               :bigint           not null, primary key
#  min_grade        :integer
#  optional         :boolean
#  career_id        :bigint           not null
#  qualification_id :bigint           not null
#
# Indexes
#
#  index_career_qualifications_on_career_id                       (career_id)
#  index_career_qualifications_on_career_id_and_qualification_id  (career_id,qualification_id) UNIQUE
#  index_career_qualifications_on_min_grade                       (min_grade)
#  index_career_qualifications_on_optional                        (optional)
#  index_career_qualifications_on_qualification_id                (qualification_id)
#
FactoryBot.define do
  # rubocop:enable Metrics/BlockLength

  factory :career_qualification do
    association :career
    association :qualification
    optional { false }
    min_grade { 60 }
  end

  # Entry level qualifications for software engineers
  factory :software_engineer_gcse, class: 'CareerQualification' do
    association :career, factory: :career # Junior software engineer
    association :qualification, factory: :gcse
    optional { false }
    min_grade { 5 } # 1-100 scale, converted for either 9-1 or GCSE, so a 7 is same as A at 70, 9 is 95 etc
  end

  factory :software_engineer_a_level, class: 'CareerQualification' do
    association :career, factory: :career # Junior software engineer
    association :qualification, factory: :a_level
    optional { false }
    min_grade { 6 } # 1-7 for A* - U, 5 is B
  end

  # Required bachelor's degree qualification for software engineer
  factory :software_engineer_degree, class: 'CareerQualification' do
    association :career, factory: :career # Junior software engineer
    association :qualification, factory: :bachelors_honours_degree
    optional { false }
    min_grade { 60 } # 2:1 equivalent
  end

  # Required bachelor's degree qualification for data scientist
  factory :data_scientist_degree, class: 'CareerQualification' do
    association :career, factory: :data_scientist_career
    association :qualification, factory: :bachelors_honours_degree
    optional { false }
    min_grade { 65 } # Higher requirement for data science
  end

  # Optional certifications for cybersecurity
  factory :cybersecurity_cisco_certification, class: 'CareerQualification' do
    association :career, factory: :cybersecurity_career
    association :qualification, factory: :cisco_certification
    optional { true }
    min_grade { 1 }
  end

  # Required AWS certification for mid-level roles
  factory :aws_certification_requirement, class: 'CareerQualification' do
    association :career, factory: :mid_level_career
    association :qualification, factory: :aws_certification
    optional { false }
    min_grade { 1 }
  end

  # Required master's degree for senior roles
  factory :senior_masters_requirement, class: 'CareerQualification' do
    association :career, factory: :senior_career
    association :qualification, factory: :masters_degree
    optional { false }
    min_grade { 65 }
  end

  # Required master's degree for research scientist
  factory :research_masters_requirement, class: 'CareerQualification' do
    association :career, factory: :researcher
    association :qualification, factory: :masters_degree
    optional { false }
    min_grade { 70 } # Higher requirement for research
  end

  # PhD for research scientist
  factory :research_phd_requirement, class: 'CareerQualification' do
    association :career, factory: :researcher
    association :qualification, factory: :phd
    optional { true } # Optional but preferred
    min_grade { 70 }
  end
end
