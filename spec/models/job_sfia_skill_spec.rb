# frozen_string_literal: true

# == Schema Information
#
# Table name: job_sfia_skills
#
#  id            :bigint           not null, primary key
#  sfia_level    :integer
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  job_id        :bigint           not null
#  sfia_skill_id :bigint           not null
#
# Indexes
#
#  index_job_sfia_skills_on_id                        (id) UNIQUE
#  index_job_sfia_skills_on_job_id                    (job_id)
#  index_job_sfia_skills_on_job_id_and_sfia_skill_id  (job_id,sfia_skill_id) UNIQUE
#  index_job_sfia_skills_on_sfia_skill_id             (sfia_skill_id)
#
# Foreign Keys
#
#  fk_rails_...  (job_id => jobs.id)
#  fk_rails_...  (sfia_skill_id => sfia_skills.id)
#

require 'rails_helper'

RSpec.describe JobSfiaSkill, type: :model do
  let(:industry)    { create(:industry) }
  let(:career_type) { create(:career_type) }
  let(:career)      { create(:career, career_type: career_type) }
  let(:job)         { create(:job, industry: industry, career: career) }
  let(:sfia_skill)  { create(:sfia_skill) }

  subject { build(:job_sfia_skill, job: job, sfia_skill: sfia_skill, sfia_level: 4) }

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(subject).to be_valid
    end

    it 'is not valid without a job' do
      subject.job = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:job]).to include('must exist')
    end

    it 'is not valid without a SFIA skill' do
      subject.sfia_skill = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:sfia_skill]).to include('must exist')
    end

    it 'is not valid without a SFIA level' do
      subject.sfia_level = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:sfia_level]).to include("can't be blank")
    end

    it 'is not valid if a duplicate job and sfia_skill combo exists' do
      create(:job_sfia_skill, job: job, sfia_skill: sfia_skill, sfia_level: 3)
      duplicate = build(:job_sfia_skill, job: job, sfia_skill: sfia_skill, sfia_level: 4)

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:sfia_skill_id]).to include('has already been taken')
    end
  end

  describe 'associations' do
    it 'belongs to a job' do
      expect(subject.job).to eq(job)
    end

    it 'belongs to a SFIA skill' do
      expect(subject.sfia_skill).to eq(sfia_skill)
    end
  end

  describe 'database indexes' do
    it 'has a unique index on [job_id, sfia_skill_id]' do
      indexes = ActiveRecord::Base.connection.indexes(:job_sfia_skills)
      unique_index = indexes.find { |i| i.columns == %w[job_id sfia_skill_id] }
      expect(unique_index).not_to be_nil
      expect(unique_index.unique).to be true
    end
  end
end
