# frozen_string_literal: true

# rubocop:disable Metrics/BlockLength

# == Schema Information
#
# Table name: career_sfia_skills
#
#  id            :bigint           not null, primary key
#  sfia_level    :integer
#  career_id     :bigint           not null
#  sfia_skill_id :bigint           not null
#
# Indexes
#
#  index_career_sfia_skills_on_career_id                    (career_id)
#  index_career_sfia_skills_on_career_id_and_sfia_skill_id  (career_id,sfia_skill_id) UNIQUE
#  index_career_sfia_skills_on_sfia_level                   (sfia_level)
#  index_career_sfia_skills_on_sfia_skill_id                (sfia_skill_id)
#
FactoryBot.define do
  # rubocop:enable Metrics/BlockLength

  factory :career_sfia_skill do
    association :career
    association :sfia_skill
    sfia_level { 2 }
  end

  # Software Engineer Skills
  factory :junior_programming_skill, class: 'CareerSfiaSkill' do
    association :career, factory: :career # Junior software engineer
    association :sfia_skill, factory: :programming_skill
    sfia_level { 2 }
  end

  factory :junior_testing_skill, class: 'CareerSfiaSkill' do
    association :career, factory: :career # Junior software engineer
    association :sfia_skill, factory: :testing_skill
    sfia_level { 2 }
  end

  factory :mid_level_programming_skill, class: 'CareerSfiaSkill' do
    association :career, factory: :mid_level_career
    association :sfia_skill, factory: :programming_skill
    sfia_level { 3 }
  end

  factory :mid_level_testing_skill, class: 'CareerSfiaSkill' do
    association :career, factory: :mid_level_career
    association :sfia_skill, factory: :testing_skill
    sfia_level { 3 }
  end

  factory :senior_programming_skill, class: 'CareerSfiaSkill' do
    association :career, factory: :senior_career
    association :sfia_skill, factory: :programming_skill
    sfia_level { 5 }
  end

  factory :senior_testing_skill, class: 'CareerSfiaSkill' do
    association :career, factory: :senior_career
    association :sfia_skill, factory: :testing_skill
    sfia_level { 4 }
  end

  # Data Scientist Skills
  factory :data_scientist_programming_skill, class: 'CareerSfiaSkill' do
    association :career, factory: :data_scientist_career
    association :sfia_skill, factory: :programming_skill
    sfia_level { 2 }
  end

  factory :data_scientist_analytics_skill, class: 'CareerSfiaSkill' do
    association :career, factory: :data_scientist_career
    association :sfia_skill, factory: :data_analysis_skill
    sfia_level { 3 }
  end

  factory :data_scientist_datascience_skill, class: 'CareerSfiaSkill' do
    association :career, factory: :data_scientist_career
    association :sfia_skill, factory: :data_science_skill
    sfia_level { 3 }
  end

  factory :data_scientist_visualization_skill, class: 'CareerSfiaSkill' do
    association :career, factory: :data_scientist_career
    association :sfia_skill, factory: :data_visualization_skill
    sfia_level { 2 }
  end

  # Cybersecurity Skills
  factory :cybersecurity_programming_skill, class: 'CareerSfiaSkill' do
    association :career, factory: :cybersecurity_career
    association :sfia_skill, factory: :programming_skill
    sfia_level { 2 }
  end

  factory :cybersecurity_security_skill, class: 'CareerSfiaSkill' do
    association :career, factory: :cybersecurity_career
    association :sfia_skill, factory: :information_security_skill
    sfia_level { 3 }
  end

  factory :cybersecurity_forensics_skill, class: 'CareerSfiaSkill' do
    association :career, factory: :cybersecurity_career
    association :sfia_skill, factory: :digital_forensics_skill
    sfia_level { 2 }
  end

  # Researcher Skills
  factory :researcher_programming_skill, class: 'CareerSfiaSkill' do
    association :career, factory: :researcher
    association :sfia_skill, factory: :programming_skill
    sfia_level { 3 }
  end

  factory :researcher_data_analysis_skill, class: 'CareerSfiaSkill' do
    association :career, factory: :researcher
    association :sfia_skill, factory: :data_analysis_skill
    sfia_level { 4 }
  end

  factory :researcher_formal_research_skill, class: 'CareerSfiaSkill' do
    association :career, factory: :researcher
    association :sfia_skill, factory: :formal_research_skill
    sfia_level { 4 }
  end
end
