# frozen_string_literal: true

# == Schema Information
#
# Table name: user_qualifications
#
#  id               :bigint           not null, primary key
#  grade            :integer
#  qualification_id :bigint           not null
#  user_id          :bigint           not null
#
# Indexes
#
#  index_user_qualifications_on_grade                         (grade)
#  index_user_qualifications_on_qualification_id              (qualification_id)
#  index_user_qualifications_on_user_id                       (user_id)
#  index_user_qualifications_on_user_id_and_qualification_id  (user_id,qualification_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (qualification_id => qualifications.id)
#  fk_rails_...  (user_id => users.id)
#
FactoryBot.define do
  factory :user_qualification do
    association :user
    association :qualification
    grade { 60 }
  end

  # GCSE qualifications
  factory :gcse_qualification, class: 'UserQualification' do
    association :user
    association :qualification, factory: :gcse
    grade { 70 } # Grade A
  end

  # A-Level qualifications
  factory :a_level_qualification, class: 'UserQualification' do
    association :user
    association :qualification, factory: :a_level
    grade { 80 } # Grade A*
  end

  # Degree qualifications
  factory :degree_qualification, class: 'UserQualification' do
    association :user
    association :qualification, factory: :bachelors_honours_degree
    grade { 65 } # 2:1
  end

  # Professional certifications (pass/fail)
  factory :certification_qualification, class: 'UserQualification' do
    association :user
    association :qualification, factory: :aws_certification
    grade { 1 } # Pass
  end

  # Qualifications without grades
  factory :qualification_without_grade, class: 'UserQualification' do
    association :user
    association :qualification, factory: :cisco_certification
    grade { nil }
  end
end
