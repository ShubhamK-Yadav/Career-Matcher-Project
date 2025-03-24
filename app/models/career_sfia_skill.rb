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
# Foreign Keys
#
#  fk_rails_...  (career_id => careers.id)
#  fk_rails_...  (sfia_skill_id => sfia_skills.id)
#
class CareerSfiaSkill < ApplicationRecord
  belongs_to :career
  belongs_to :sfia_skill

  validates :sfia_level, numericality: {only_integer: true}, allow_nil: true
end
