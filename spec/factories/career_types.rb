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
  factory :career_type do
    sequence(:title) { |n| "Career Type #{n}" }
    description { 'Description for career type' }
  end

  # Career types based on seed data
  factory :software_developer_type, class: 'CareerType' do
    title { 'Software Engineer' }
    description { 'A software engineer designs, develops, and maintains software applications' }
  end

  factory :data_scientist_type, class: 'CareerType' do
    title { 'Data Scientist' }
    description { 'A data scientist analyzes and interprets complex data to inform business decisions' }
  end

  factory :cybersecurity_type, class: 'CareerType' do
    title { 'Cybersecurity Engineer' }
    description { 'Roles focused on information security and cybersecurity' }
  end

  factory :research_scientist_type, class: 'CareerType' do
    title { 'Research Scientist' }
    description { 'Roles focused on scientific research and innovation' }
  end

  factory :project_manager_type, class: 'CareerType' do
    title { 'Project Manager' }
    description { 'A project manager plans, executes, and oversees projects to ensure successful delivery' }
  end

  factory :devops_engineer_type, class: 'CareerType' do
    title { 'DevOps Engineer' }
    description { 'Roles focused on software development and IT operations' }
  end

  factory :systems_architect_type, class: 'CareerType' do
    title { 'Systems Architect' }
    description { 'Roles focused on system design and architecture' }
  end

  factory :computer_forensic_analyst_type, class: 'CareerType' do
    title { 'Computer Forensic Analyst' }
    description { 'Roles focused on digital forensics and cybercrime investigation' }
  end
end
