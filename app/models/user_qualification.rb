# frozen_string_literal: true

# == Schema Information
#
# Table name: user_qualifications
#
#  id               :bigint           not null, primary key
#  grade            :integer
#  qualification_id :bigint           not null
#  user_id          :bigint           not null
#
# Indexes
#
#  index_user_qualifications_on_grade                         (grade)
#  index_user_qualifications_on_qualification_id              (qualification_id)
#  index_user_qualifications_on_user_id                       (user_id)
#  index_user_qualifications_on_user_id_and_qualification_id  (user_id,qualification_id) UNIQUE
#
class UserQualification < ApplicationRecord
  belongs_to :user
  belongs_to :qualification

  validates :user_id, uniqueness: { scope: :qualification_id, message: 'already has this qualification' }
  validates :grade, presence: { message: "can't be blank" },
                    numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 100,
                                    message: 'must be a valid grade (0-99)' }

  def grade_text
    return nil if grade.nil?

    qualification.grade_text(grade)
  end

  scope :with_qualification, -> { includes(:qualification) }
end
