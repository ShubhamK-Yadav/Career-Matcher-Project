# frozen_string_literal: true

# == Schema Information
#
# Table name: sfia_skills
#
#  id                       :bigint           not null, primary key
#  acronym                  :string
#  description              :text
#  link                     :string
#  time_estimation_in_weeks :integer
#  title                    :string
#
# Indexes
#
#  index_sfia_skills_on_acronym  (acronym)
#  index_sfia_skills_on_link     (link) UNIQUE
#  index_sfia_skills_on_title    (title)
#
FactoryBot.define do
  factory :sfia_skill do
    sequence(:title) { |n| "SFIA Skill #{n}" }
    sequence(:acronym) { |n| format('SK%02d', n) }  # Ensures 4 characters (SK01, SK02, etc.)
    description { 'Description for SFIA skill' }
    sequence(:link) { |n| "https://sfia-online.org/en/sfia-9/skills/SK#{n}" }
    time_estimation_in_weeks { 4 }
  end

  # Programming/Development Skills
  factory :programming_skill, class: 'SfiaSkill' do
    title { 'Programming/Software Development' }
    acronym { 'PROG' }
    description { 'Developing software components to deliver value to stakeholders.' }
    link { 'https://sfia-online.org/en/sfia-9/skills/programming-software-development' }
    time_estimation_in_weeks { 4 }
  end

  factory :testing_skill, class: 'SfiaSkill' do
    title { 'Functional Testing' }
    acronym { 'TEST' }
    description do
      'Assessing specified or unspecified functional requirements and characteristics of products, ' \
        'systems and services through investigation and testing.'
    end
    link { 'https://sfia-online.org/en/sfia-9/skills/functional-testing' }
    time_estimation_in_weeks { 4 }
  end

  # Data Skills
  factory :data_analysis_skill, class: 'SfiaSkill' do
    title { 'Data Analytics' }
    acronym { 'DAAN' }
    description do
      'Enabling data-driven decision making by extracting, analysing from various data sources.'
    end
    link { 'https://sfia-online.org/en/sfia-9/skills/data-analytics' }
    time_estimation_in_weeks { 4 }
  end

  factory :data_science_skill, class: 'SfiaSkill' do
    title { 'Data Science' }
    acronym { 'DATS' }
    description { 'Using math, stats, and machine learning to analyze data and make predictions.' }
    link { 'https://sfia-online.org/en/sfia-9/skills/data-science' }
  end

  factory :data_engineering_skill, class: 'SfiaSkill' do
    title { 'Data Engineering' }
    acronym { 'DENG' }
    description { 'Building and maintaining data systems for reliable data processing and storage.' }
    link { 'https://sfia-online.org/en/sfia-9/skills/data-engineering' }
    time_estimation_in_weeks { 4 }
  end

  factory :data_visualization_skill, class: 'SfiaSkill' do
    title { 'Data Visualisation' }
    acronym { 'VISL' }
    description { 'Creating clear visual representations of data to help people understand it better.' }
    link { 'https://sfia-online.org/en/sfia-9/skills/data-visualisation' }
    time_estimation_in_weeks { 4 }
  end

  # Security Skills
  factory :information_security_skill, class: 'SfiaSkill' do
    title { 'Information Security' }
    acronym { 'SCTY' }
    description { 'Defining and operating a framework of security controls and security management strategies.' }
    link { 'https://sfia-online.org/en/sfia-9/skills/information-security' }
    time_estimation_in_weeks { 4 }
  end

  factory :cybercrime_investigation_skill, class: 'SfiaSkill' do
    title { 'Cybercrime Investigation' }
    acronym { 'CRIM' }
    description { 'Investigating cybercrimes, gathering evidence, and working with legal teams.' }
    link { 'https://sfia-online.org/en/sfia-9/skills/cybercrime-investigation' }
    time_estimation_in_weeks { 4 }
  end

  factory :digital_forensics_skill, class: 'SfiaSkill' do
    title { 'Digital Forensics' }
    acronym { 'DGFS' }
    description { 'Recovering and investigating material found in digital devices.' }
    link { 'https://sfia-online.org/en/sfia-9/skills/digital-forensics' }
    time_estimation_in_weeks { 4 }
  end

  # Project Management Skills
  factory :project_management_skill, class: 'SfiaSkill' do
    title { 'Project Management' }
    acronym { 'PRMG' }
    description { 'Leading projects to successful completion using appropriate management methods.' }
    link { 'https://sfia-online.org/en/sfia-9/skills/project-management' }
    time_estimation_in_weeks { 4 }
  end

  # Architecture Skills
  factory :solution_architecture_skill, class: 'SfiaSkill' do
    title { 'Solution Architecture' }
    acronym { 'ARCH' }
    description { 'Designing and communicating technical solutions to meet business needs.' }
    link { 'https://sfia-online.org/en/sfia-9/skills/solution-architecture' }
    time_estimation_in_weeks { 4 }
  end

  # Research Skills
  factory :formal_research_skill, class: 'SfiaSkill' do
    title { 'Formal Research' }
    acronym { 'RSCH' }
    description do
      'Creating new knowledge through systematic research, ' \
        'experiments, and sharing findings.'
    end
    link { 'https://sfia-online.org/en/sfia-9/skills/formal-research' }
    time_estimation_in_weeks { 4 }
  end
end
