# frozen_string_literal: true

# == Schema Information
#
# Table name: career_qualifications
#
#  id                 :bigint           not null, primary key
#  grade_format       :integer
#  highly_recommended :boolean
#  min_grade          :integer
#  career_id          :bigint           not null
#  qualification_id   :bigint           not null
#
# Indexes
#
#  index_career_qualifications_on_career_id_and_qualification_id  (career_id,qualification_id)
#  index_career_qualifications_on_grade_format_and_min_grade      (grade_format,min_grade)
#  index_career_qualifications_on_highly_recommended              (highly_recommended)
#  index_career_qualifications_on_min_grade                       (min_grade)
#
class CareerQualification < ApplicationRecord
  belongs_to :career
  belongs_to :qualification

  validates :career_id, uniqueness: { scope: :qualification_id, message: 'already has this qualification' }
  validates :min_grade, presence: true
end
