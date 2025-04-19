# frozen_string_literal: true

# == Schema Information
#
# Table name: jobs
#
#  id          :bigint           not null, primary key
#  description :text
#  title       :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  career_id   :bigint           not null
#  industry_id :bigint           not null
#
# Indexes
#
#  index_jobs_on_career_id    (career_id)
#  index_jobs_on_industry_id  (industry_id)
#
# Foreign Keys
#
#  fk_rails_...  (career_id => careers.id)
#  fk_rails_...  (industry_id => industries.id)
#
require 'rails_helper'

RSpec.describe Job, type: :model do
  let(:career_type) { create(:career_type) }
  let(:career) { create(:career, career_type: career_type) }
  let(:industry) { create(:industry) }
  let(:job) { build(:job, career: career, industry: industry) }

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(job).to be_valid
    end

    it 'is not valid without a title' do
      job.title = nil
      expect(job).not_to be_valid
      expect(job.errors[:title]).to include("can't be blank")
    end

    it 'is not valid without a career' do
      job.career = nil
      expect(job).not_to be_valid
      expect(job.errors[:career]).to include('must exist')
    end

    it 'is not valid without an industry' do
      job.industry = nil
      expect(job).not_to be_valid
      expect(job.errors[:industry]).to include('must exist')
    end
  end

  describe 'associations' do
    it 'belongs to a career' do
      expect(job.career).to eq(career)
    end

    it 'belongs to an industry' do
      expect(job.industry).to eq(industry)
    end

    it 'delegates career_type to career' do
      expect(job.career_type).to eq(career_type)
    end
  end
end
