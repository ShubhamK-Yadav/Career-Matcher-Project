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
require 'rails_helper'

RSpec.describe SfiaSkill, type: :model do
  let(:career) { create(:career) }
  let(:sfia_skill) { create(:programming_skill, acronym: 'ABCD', title: 'Programming', link: 'https://sfia-online.org/en/programming') }
  let(:career_sfia_skill_prepped) { create(:career_sfia_skill, sfia_skill: sfia_skill, career: career) }

  describe 'associations' do
    it 'has many careers through career_sfia_skills' do
      career_sfia_skill_prepped # This ensures the record is created
      sfia_skill.reload
      expect(sfia_skill.careers.map(&:id)).to include(career.id)
    end
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(sfia_skill).to be_valid
    end

    it 'is not valid without a title' do
      sfia_skill.title = nil
      expect(sfia_skill).not_to be_valid
      expect(sfia_skill.errors[:title]).to include("can't be blank")
    end

    it 'is not valid without an acronym' do
      sfia_skill.acronym = nil
      expect(sfia_skill).not_to be_valid
      expect(sfia_skill.errors[:acronym]).to include('is required')
    end
  end

  describe 'indexes' do
    it 'has an index on acronym' do
      expect(SfiaSkill.connection.index_exists?(:sfia_skills, :acronym)).to be true
    end

    it 'has an index on title' do
      expect(SfiaSkill.connection.index_exists?(:sfia_skills, :title)).to be true
    end
  end

  describe 'dependent destroy' do
    it 'destroys associated career_sfia_skills when destroyed' do
      career_sfia_skill_prepped # This ensures the record is created
      initial_count = CareerSfiaSkill.count
      sfia_skill.destroy
      expect(CareerSfiaSkill.count).to eq(initial_count - 1)
    end
  end

  describe '.total_time_estimation_in_weeks' do
    it 'calculates the total time estimation for a given set of SFIA skills' do
      skill1 = create(:sfia_skill, time_estimation_in_weeks: 8, acronym: 'SK01')
      skill2 = create(:sfia_skill, time_estimation_in_weeks: 4, acronym: 'SK02')
      skill3 = create(:sfia_skill, time_estimation_in_weeks: 20, acronym: 'SK03')

      expect(SfiaSkill.total_time_estimation_in_weeks([skill1, skill2, skill3])).to eq('32 weeks')
    end

    it 'returns 0 weeks if the given set of SFIA skills is empty' do
      expect(SfiaSkill.total_time_estimation_in_weeks([])).to eq('0 weeks')
    end
  end
end
