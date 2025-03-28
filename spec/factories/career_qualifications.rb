# frozen_string_literal: true

# == Schema Information
#
# Table name: career_qualifications
#
#  grade_format     :integer
#  min_grade        :integer
#  optional         :boolean
#  career_id        :bigint           not null
#  qualification_id :bigint           not null
#
# Indexes
#
#  index_career_qualifications_on_career_id_and_qualification_id  (career_id,qualification_id)
#  index_career_qualifications_on_grade_format_and_min_grade      (grade_format,min_grade)
#  index_career_qualifications_on_min_grade                       (min_grade)
#  index_career_qualifications_on_optional                        (optional)
#
FactoryBot.define do
  factory :career_qualification do
    career { nil }
    qualification { nil }
    optional { false }
  end
end
