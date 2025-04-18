# frozen_string_literal: true

# == Schema Information
#
# Table name: career_qualifications
#
#  id               :bigint           not null, primary key
#  min_grade        :integer
#  optional         :boolean
#  career_id        :bigint           not null
#  qualification_id :bigint           not null
#
# Indexes
#
#  index_career_qualifications_on_career_id                       (career_id)
#  index_career_qualifications_on_career_id_and_qualification_id  (career_id,qualification_id) UNIQUE
#  index_career_qualifications_on_min_grade                       (min_grade)
#  index_career_qualifications_on_optional                        (optional)
#  index_career_qualifications_on_qualification_id                (qualification_id)
#
class CareerQualification < ApplicationRecord
  belongs_to :career
  belongs_to :qualification

  validates :career_id, uniqueness: { scope: :qualification_id, message: 'already has this qualification' }

  # Weary about performance with the N+1 on the grade_text but it's an O(1) method, not a search, so if eager loading
  # works with the with_qualification scope should be fine.
  def grade_text
    return nil if min_grade.nil?

    qualification.grade_text(min_grade)
  end

  scope :with_qualification, -> { includes(:qualification) }
end
