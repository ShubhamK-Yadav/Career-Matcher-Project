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
FactoryBot.define do
  factory :job_sfia_skill do
    association :job
    association :sfia_skill
    sfia_level { 3 } # Provide a default valid level
  end
end
