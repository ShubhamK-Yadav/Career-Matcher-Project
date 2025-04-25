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
#  index_job_sfia_skills_on_job_id                    (job_id)
#  index_job_sfia_skills_on_job_id_and_sfia_skill_id  (job_id,sfia_skill_id) UNIQUE
#  index_job_sfia_skills_on_sfia_skill_id             (sfia_skill_id)
#
# Foreign Keys
#
#  fk_rails_...  (job_id => jobs.id)
#  fk_rails_...  (sfia_skill_id => sfia_skills.id)
#
class JobSfiaSkill < ApplicationRecord
  belongs_to :job
  belongs_to :sfia_skill

  validates :sfia_level, presence: true
  validates :job_id, uniqueness: { scope: :sfia_skill_id }
  validates :sfia_skill_id, uniqueness: { scope: :job_id }
end
