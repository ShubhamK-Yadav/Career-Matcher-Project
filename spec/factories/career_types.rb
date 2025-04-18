# frozen_string_literal: true

# rubocop:disable Metrics/BlockLength

# == Schema Information
#
# Table name: career_types
#
#  id          :bigint           not null, primary key
#  description :text
#  title       :string
#
# Indexes
#
#  index_career_types_on_title  (title) UNIQUE
#
FactoryBot.define do
  # rubocop:enable Metrics/BlockLength

  factory :career_type do
    sequence(:title) { |n| "Career Type #{n}" }
    sequence(:description) { |n| "Description for career type #{n}" }
  end

  # Career types based on seed data
  factory :software_developer_type, class: 'CareerType' do
    title { 'Software Engineer' }
    description { 'A software engineer designs, develops, and maintains software applications' }
    after(:create) do |career_type|
      industries = [
        Industry.find_or_create_by!(name: 'Technology'),
        Industry.find_or_create_by!(name: 'Finance & Banking'),
        Industry.find_or_create_by!(name: 'Healthcare'),
        Industry.find_or_create_by!(name: 'Education'),
        Industry.find_or_create_by!(name: 'Government')
      ]
      industries.each do |industry|
        create(:industry_career, career_type: career_type, industry: industry)
      end
    end
  end

  factory :data_scientist_type, class: 'CareerType' do
    title { 'Data Scientist' }
    description { 'A data scientist analyzes and interprets complex data to inform business decisions' }
    after(:create) do |career_type|
      industries = [
        Industry.find_or_create_by!(name: 'Technology'),
        Industry.find_or_create_by!(name: 'Finance & Banking'),
        Industry.find_or_create_by!(name: 'Healthcare'),
        Industry.find_or_create_by!(name: 'Education'),
        Industry.find_or_create_by!(name: 'Government')
      ]
      industries.each do |industry|
        create(:industry_career, career_type: career_type, industry: industry)
      end
    end
  end

  factory :cybersecurity_type, class: 'CareerType' do
    title { 'Cybersecurity Engineer' }
    description { 'Roles focused on information security and cybersecurity' }
    after(:create) do |career_type|
      industries = [
        Industry.find_or_create_by!(name: 'Technology'),
        Industry.find_or_create_by!(name: 'Finance & Banking'),
        Industry.find_or_create_by!(name: 'Healthcare'),
        Industry.find_or_create_by!(name: 'Government')
      ]
      industries.each do |industry|
        create(:industry_career, career_type: career_type, industry: industry)
      end
    end
  end

  factory :research_scientist_type, class: 'CareerType' do
    title { 'Research Scientist' }
    description { 'Roles focused on scientific research and innovation' }
    after(:create) do |career_type|
      industries = [
        Industry.find_or_create_by!(name: 'Technology'),
        Industry.find_or_create_by!(name: 'Finance & Banking'),
        Industry.find_or_create_by!(name: 'Healthcare'),
        Industry.find_or_create_by!(name: 'Government'),
        Industry.find_or_create_by!(name: 'Education'),
        Industry.find_or_create_by!(name: 'Research')
      ]
      industries.each do |industry|
        create(:industry_career, career_type: career_type, industry: industry)
      end
    end
  end

  factory :project_manager_type, class: 'CareerType' do
    title { 'Project Manager' }
    description { 'A project manager plans, executes, and oversees projects to ensure successful delivery' }
    after(:create) do |career_type|
      industries = [
        Industry.find_or_create_by!(name: 'Technology'),
        Industry.find_or_create_by!(name: 'Finance & Banking'),
        Industry.find_or_create_by!(name: 'Healthcare'),
        Industry.find_or_create_by!(name: 'Education'),
        Industry.find_or_create_by!(name: 'Government')
      ]
      industries.each do |industry|
        create(:industry_career, career_type: career_type, industry: industry)
      end
    end
  end

  factory :devops_engineer_type, class: 'CareerType' do
    title { 'DevOps Engineer' }
    description { 'Roles focused on software development and IT operations' }
    after(:create) do |career_type|
      industries = [
        Industry.find_or_create_by!(name: 'Technology'),
        Industry.find_or_create_by!(name: 'Finance & Banking'),
        Industry.find_or_create_by!(name: 'Healthcare'),
        Industry.find_or_create_by!(name: 'Government')
      ]
      industries.each do |industry|
        create(:industry_career, career_type: career_type, industry: industry)
      end
    end
  end

  factory :systems_architect_type, class: 'CareerType' do
    title { 'Systems Architect' }
    description { 'Roles focused on system design and architecture' }
    after(:create) do |career_type|
      industries = [
        Industry.find_or_create_by!(name: 'Technology'),
        Industry.find_or_create_by!(name: 'Finance & Banking'),
        Industry.find_or_create_by!(name: 'Healthcare'),
        Industry.find_or_create_by!(name: 'Government')
      ]
      industries.each do |industry|
        create(:industry_career, career_type: career_type, industry: industry)
      end
    end
  end

  factory :site_reliability_engineer_type, class: 'CareerType' do
    title { 'Site Reliability Engineer' }
    description { 'Roles focused on site reliability and system performance' }
    after(:create) do |career_type|
      industries = [
        Industry.find_or_create_by!(name: 'Technology'),
        Industry.find_or_create_by!(name: 'Finance & Banking'),
        Industry.find_or_create_by!(name: 'Healthcare'),
        Industry.find_or_create_by!(name: 'Government')
      ]
      industries.each do |industry|
        create(:industry_career, career_type: career_type, industry: industry)
      end
    end
  end

  factory :computer_forensic_analyst_type, class: 'CareerType' do
    title { 'Computer Forensic Analyst' }
    description { 'Roles focused on digital forensics and cybercrime investigation' }
    after(:create) do |career_type|
      industries = [
        Industry.find_or_create_by!(name: 'Technology'),
        Industry.find_or_create_by!(name: 'Finance & Banking'),
        Industry.find_or_create_by!(name: 'Healthcare'),
        Industry.find_or_create_by!(name: 'Government'),
        Industry.find_or_create_by!(name: 'Telecommunications')
      ]
      industries.each do |industry|
        create(:industry_career, career_type: career_type, industry: industry)
      end
    end
  end

  factory :department_manager_type, class: 'CareerType' do
    title { 'Department Manager' }
    description { 'Roles focused on managing teams and departments' }
    after(:create) do |career_type|
      industries = [
        Industry.find_or_create_by!(name: 'Technology'),
        Industry.find_or_create_by!(name: 'Finance & Banking'),
        Industry.find_or_create_by!(name: 'Healthcare'),
        Industry.find_or_create_by!(name: 'Government'),
        Industry.find_or_create_by!(name: 'Education')
      ]
      industries.each do |industry|
        create(:industry_career, career_type: career_type, industry: industry)
      end
    end
  end
end
