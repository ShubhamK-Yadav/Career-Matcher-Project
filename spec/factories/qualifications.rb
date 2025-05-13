# frozen_string_literal: true

# == Schema Information
#
# Table name: qualifications
#
#  id              :bigint           not null, primary key
#  description     :text
#  education_level :integer
#  grade_format    :integer          not null
#  prefix          :string
#  title           :string
#
# Indexes
#
#  index_qualifications_on_education_level  (education_level)
#  index_qualifications_on_grade_format     (grade_format)
#  index_qualifications_on_prefix           (prefix)
#  index_qualifications_on_title            (title)
#
FactoryBot.define do
  factory :qualification do
    sequence(:title) { |n| "Qualification #{n}" }
    sequence(:prefix) { |n| "QF#{n}" }
    description { 'Description for qualification' }
    education_level { 1 }
    grade_format { 0 } # percentage by default
  end

  factory :gcse, class: 'Qualification' do
    title { 'GCSE Mathematics' }
    prefix { 'GCSE' }
    description { 'General Certificate of Secondary Education in mathematics' }
    education_level { 2 }
    grade_format { 1 } # gcse_9_1
  end

  factory :a_level, class: 'Qualification' do
    title { ' A-Level Mathematics' }
    prefix { 'A-Level' }
    description { 'Advanced level qualification in mathematics' }
    education_level { 3 }
    grade_format { 2 } # a_level
  end

  factory :foundation_degree, class: 'Qualification' do
    title { 'Foundation Degree in Computing' }
    prefix { 'FdSc' }
    description { 'Higher education qualification in computing' }
    education_level { 5 }
    grade_format { 5 } # degree_class
  end

  # Higher Education Qualifications
  factory :bachelors_honours_degree, class: 'Qualification' do
    title { 'Bachelor of Honours Degree in Computer Science' }
    prefix { 'BSc' }
    description { 'Undergraduate degree in computer science' }
    education_level { 6 }
    grade_format { 5 } # degree_class
  end

  factory :masters_degree, class: 'Qualification' do
    title { "Master's Degree in Computer Science" }
    prefix { 'MSc' }
    description { 'Postgraduate degree in computer science' }
    education_level { 7 }
    grade_format { 5 } # degree_class
  end

  factory :phd, class: 'Qualification' do
    title { 'Doctor of Philosophy in Computer Science' }
    prefix { 'DPhil' }
    description { 'Doctoral degree in computer science' }
    education_level { 8 }
    grade_format { 5 } # degree_class
  end

  # Professional Qualifications
  factory :cisco_certification, class: 'Qualification' do
    title { 'Cisco Certified Network Associate' }
    prefix { 'CCNA' }
    description { 'Professional networking certification' }
    education_level { 0 }
    grade_format { 6 } # pass_fail
  end

  factory :aws_certification, class: 'Qualification' do
    title { 'AWS Certified Solutions Architect' }
    prefix { 'AWS-CSA' }
    description { 'Cloud computing certification' }
    education_level { 0 }
    grade_format { 6 } # pass_fail
  end
end
