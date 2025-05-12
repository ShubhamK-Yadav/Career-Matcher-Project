# frozen_string_literal: true

# == Schema Information
#
# Table name: job_qualifications
#
#  id               :bigint           not null, primary key
#  grade_format     :integer
#  min_grade        :integer
#  optional         :boolean
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  job_id           :bigint           not null
#  qualification_id :bigint           not null
#
# Indexes
#
#  index_job_qualifications_on_grade_format_and_min_grade   (grade_format,min_grade)
#  index_job_qualifications_on_job_id                       (job_id)
#  index_job_qualifications_on_job_id_and_qualification_id  (job_id,qualification_id) UNIQUE
#  index_job_qualifications_on_min_grade                    (min_grade)
#  index_job_qualifications_on_optional                     (optional)
#  index_job_qualifications_on_qualification_id             (qualification_id)
#
# Foreign Keys
#
#  fk_rails_...  (job_id => jobs.id)
#  fk_rails_...  (qualification_id => qualifications.id)
#
class JobQualification < ApplicationRecord
  belongs_to :job
  belongs_to :qualification

  validates :job_id, uniqueness: { scope: :qualification_id, message: 'already has this qualification' }
  validates :min_grade, presence: true
end
