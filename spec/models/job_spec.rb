# frozen_string_literal: true

# == Schema Information
#
# Table name: jobs
#
#  id             :bigint           not null, primary key
#  description    :text
#  title          :string
#  views_count    :integer          default(0), not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  career_id      :bigint           not null
#  career_type_id :bigint           not null
#  industry_id    :bigint           not null
#
# Indexes
#
#  index_jobs_on_career_id       (career_id)
#  index_jobs_on_career_type_id  (career_type_id)
#  index_jobs_on_industry_id     (industry_id)
#
# Foreign Keys
#
#  fk_rails_...  (career_id => careers.id)
#  fk_rails_...  (career_type_id => career_types.id)
#  fk_rails_...  (industry_id => industries.id)
#

require 'rails_helper'

RSpec.describe Job, type: :model do
  let(:industry)      { create(:industry) }
  let(:career_type)   { create(:career_type) }
  let(:career)        { create(:career, career_type: career_type) }
  let(:sfia_skill)    { create(:sfia_skill, acronym: 'SK01') }
  let(:job)           { create(:job, industry: industry, career: career, career_type: career_type) }
  let!(:job_sfia_skill) { create(:job_sfia_skill, job: job, sfia_skill: sfia_skill) }

  describe 'associations' do
    it 'belongs to an industry' do
      expect(job.industry).to eq(industry)
    end

    it 'belongs to a career' do
      expect(job.career).to eq(career)
    end

    it 'belongs to a career_type' do
      expect(job.career_type).to eq(career_type)
    end

    it 'has many job_sfia_skills' do
      expect(job.job_sfia_skills).to include(job_sfia_skill)
    end

    it 'has many sfia_skills through job_sfia_skills' do
      expect(job.sfia_skills).to include(sfia_skill)
    end
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(job).to be_valid
    end

    it 'is invalid without a title' do
      job.title = nil
      expect(job).not_to be_valid
      expect(job.errors[:title]).to include("can't be blank")
    end

    it 'is invalid without a description' do
      job.description = nil
      expect(job).not_to be_valid
      expect(job.errors[:description]).to include("can't be blank")
    end

    it 'is invalid without a career' do
      job.career = nil
      expect(job).not_to be_valid
      expect(job.errors[:career]).to include('must exist')
    end

    it 'is invalid without an industry' do
      job.industry = nil
      expect(job).not_to be_valid
      expect(job.errors[:industry]).to include('must exist')
    end
  end

  describe 'nested attributes' do
    it 'allows nested attributes for job_sfia_skills' do
      attributes = {
        industry_id: industry.id,
        career_id: career.id,
        career_type_id: career_type.id,
        title: 'AI Developer',
        description: 'Builds AI systems.',
        job_sfia_skills_attributes: [{
          sfia_skill_id: sfia_skill.id,
          sfia_level: 4
        }]
      }

      new_job = Job.new(attributes)
      expect(new_job).to be_valid
      expect { new_job.save }.to change(JobSfiaSkill, :count).by(1)
    end
  end

  describe 'indexes' do
    it 'has an index on industry_id' do
      expect(Job.connection.index_exists?(:jobs, :industry_id)).to be true
    end

    it 'has an index on career_id' do
      expect(Job.connection.index_exists?(:jobs, :career_id)).to be true
    end

    it 'has an index on career_type_id' do
      expect(Job.connection.index_exists?(:jobs, :career_type_id)).to be true
    end
  end

  describe 'dependent destroy' do
    it 'destroys associated job_sfia_skills when job is destroyed' do
      job # ensure created
      expect { job.destroy }.to change(JobSfiaSkill, :count).by(-1)
    end
  end
end
