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
class Job < ApplicationRecord
  belongs_to :industry
  belongs_to :career
  belongs_to :career_type

  has_many :job_sfia_skills, dependent: :destroy
  has_many :sfia_skills, through: :job_sfia_skills

  has_many :job_qualifications, dependent: :delete_all
  has_many :qualifications, through: :job_qualifications

  accepts_nested_attributes_for :job_sfia_skills, allow_destroy: true
  accepts_nested_attributes_for :job_qualifications, allow_destroy: true
  validates :title, :description, presence: true

  ransacker :lower_title do
    Arel.sql('LOWER(jobs.title)')
  end

  def self.ransackable_attributes(_auth = nil)
    %w[
      title description created_at updated_at views_count
    ]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[career]
  end
end
