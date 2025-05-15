# frozen_string_literal: true

# rubocop:disable Metrics/BlockLength

# == Schema Information
#
# Table name: career_qualifications
#
#  id                 :bigint           not null, primary key
#  grade_format       :integer
#  highly_recommended :boolean
#  min_grade          :integer
#  career_id          :bigint           not null
#  qualification_id   :bigint           not null
#
# Indexes
#
#  index_career_qualifications_on_career_id_and_qualification_id  (career_id,qualification_id)
#  index_career_qualifications_on_grade_format_and_min_grade      (grade_format,min_grade)
#  index_career_qualifications_on_highly_recommended              (highly_recommended)
#  index_career_qualifications_on_min_grade                       (min_grade)
#
FactoryBot.define do
  # rubocop:enable Metrics/BlockLength

  factory :career_qualification do
    association :career
    association :qualification
    highly_recommended { true }
    grade_format { 1 }
    min_grade { 60 }
  end

  # Entry level qualifications for software engineers
  factory :software_engineer_gcse, class: 'CareerQualification' do
    association :career, factory: :career # Junior software engineer
    association :qualification, factory: :gcse
    highly_recommended { true }
    grade_format { 1 }
    min_grade { 60 } # Grade B or above
  end

  factory :software_engineer_a_level, class: 'CareerQualification' do
    association :career, factory: :career # Junior software engineer
    association :qualification, factory: :a_level
    highly_recommended { true }
    grade_format { 1 }
    min_grade { 70 } # Grade B or above
  end

  # Required bachelor's degree qualification for software engineer
  factory :software_engineer_degree, class: 'CareerQualification' do
    association :career, factory: :career # Junior software engineer
    association :qualification, factory: :bachelors_honours_degree
    highly_recommended { true }
    grade_format { 1 }
    min_grade { 60 } # 2:1 equivalent
  end

  # Required bachelor's degree qualification for data scientist
  factory :data_scientist_degree, class: 'CareerQualification' do
    association :career, factory: :data_scientist_career
    association :qualification, factory: :bachelors_honours_degree
    highly_recommended { true }
    grade_format { 1 }
    min_grade { 65 } # Higher requirement for data science
  end

  # highly_recommended certifications for cybersecurity
  factory :cybersecurity_cisco_certification, class: 'CareerQualification' do
    association :career, factory: :cybersecurity_career
    association :qualification, factory: :cisco_certification
    highly_recommended { true }
    grade_format { 2 }
    min_grade { 70 }
  end

  # Required AWS certification for mid-level roles
  factory :aws_certification_requirement, class: 'CareerQualification' do
    association :career, factory: :mid_level_career
    association :qualification, factory: :aws_certification
    highly_recommended { true }
    grade_format { 2 }
    min_grade { 75 }
  end

  # Required master's degree for senior roles
  factory :senior_masters_requirement, class: 'CareerQualification' do
    association :career, factory: :senior_career
    association :qualification, factory: :masters_degree
    highly_recommended { true }
    grade_format { 1 }
    min_grade { 65 }
  end

  # Required master's degree for research scientist
  factory :research_masters_requirement, class: 'CareerQualification' do
    association :career, factory: :researcher
    association :qualification, factory: :masters_degree
    highly_recommended { true }
    grade_format { 1 }
    min_grade { 70 } # Higher requirement for research
  end

  # PhD for research scientist
  factory :research_phd_requirement, class: 'CareerQualification' do
    association :career, factory: :researcher
    association :qualification, factory: :phd
    highly_recommended { false } # highly_recommended but preferred
    grade_format { 1 }
    min_grade { 70 }
  end
end
