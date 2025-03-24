# == Schema Information
#
# Table name: career_qualifications
#
#  id               :bigint           not null, primary key
#  optional         :boolean
#  career_id        :bigint           not null
#  qualification_id :bigint           not null
#
# Indexes
#
#  index_career_qualifications_on_career_id                       (career_id)
#  index_career_qualifications_on_career_id_and_qualification_id  (career_id,qualification_id) UNIQUE
#  index_career_qualifications_on_optional                        (optional)
#  index_career_qualifications_on_qualification_id                (qualification_id)
#
# Foreign Keys
#
#  fk_rails_...  (career_id => careers.id)
#  fk_rails_...  (qualification_id => qualifications.id)
#
class CareerQualification < ApplicationRecord
  belongs_to :career
  belongs_to :qualification
end
