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
class Job < ApplicationRecord
  belongs_to :industry
  belongs_to :career

  has_many :job_sfia_skills, dependent: :destroy
  has_many :sfia_skills, through: :job_sfia_skills

  has_many :job_qualifications
  has_many :qualifications, through: :job_qualifications

  accepts_nested_attributes_for :job_sfia_skills, allow_destroy: true

  validates :title, presence: true
  accepts_nested_attributes_for :job_sfia_skills, allow_destroy: true
  validates :title, :description, presence: true
end
