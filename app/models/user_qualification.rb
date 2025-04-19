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
# Foreign Keys
#
#  fk_rails_...  (qualification_id => qualifications.id)
#  fk_rails_...  (user_id => users.id)
#
class UserQualification < ApplicationRecord
  belongs_to :user
  belongs_to :qualification

  validates :user_id, uniqueness: { scope: :qualification_id, message: 'already has this qualification' }
  validates :grade, numericality: { only_integer: true }, allow_nil: true

  def grade_text
    return nil if grade.nil?

    qualification.grade_text(grade)
  end

  scope :with_qualification, -> { includes(:qualification) }
end
