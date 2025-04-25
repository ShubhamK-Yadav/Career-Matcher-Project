# frozen_string_literal: true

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
require 'rails_helper'

RSpec.describe CareerSfiaSkill, type: :model do
  let(:career) { create(:career) }
  let(:sfia_skill) { create(:sfia_skill) }
  let(:career_sfia_skill) { build(:career_sfia_skill, career: career, sfia_skill: sfia_skill) }

  describe 'associations' do
    it 'has one career' do
      expect(career_sfia_skill.career.id).to equal(career.id)
    end

    it 'has one sfia_skill' do
      expect(career_sfia_skill.sfia_skill.id).to equal(sfia_skill.id)
    end
  end
  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(career_sfia_skill).to be_valid
    end

    it 'is not valid without a career' do
      career_sfia_skill.career = nil
      expect(career_sfia_skill).not_to be_valid
    end

    it 'is not valid without a sfia_skill' do
      career_sfia_skill.sfia_skill = nil
      expect(career_sfia_skill).not_to be_valid
    end

    it 'validates sfia_level is an integer' do
      career_sfia_skill.sfia_level = 1.5
      expect(career_sfia_skill).not_to be_valid
      expect(career_sfia_skill.errors[:sfia_level]).to include('must be an integer')
    end

    it 'allows sfia_level to be nil' do
      career_sfia_skill.sfia_level = nil
      expect(career_sfia_skill).to be_valid
    end
  end

  describe 'uniqueness' do
    it 'does not allow duplicate career and sfia_skill combinations' do
      create(:career_sfia_skill, career: career, sfia_skill: sfia_skill)
      duplicate = build(:career_sfia_skill, career: career, sfia_skill: sfia_skill)
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:career_id]).to include('already has this SFIA skill')
    end
  end
end
