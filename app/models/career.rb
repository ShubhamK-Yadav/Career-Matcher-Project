# frozen_string_literal: true

# == Schema Information
#
# Table name: careers
#
#  id             :bigint           not null, primary key
#  description    :text
#  level          :integer
#  name           :string
#  salary_lower   :integer
#  salary_upper   :integer
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  career_type_id :bigint           not null
#
# Indexes
#
#  index_careers_on_career_type_id  (career_type_id)
#  index_careers_on_level           (level)
#
# Foreign Keys
#
#  fk_rails_...  (career_type_id => career_types.id)
#
class Career < ApplicationRecord
  belongs_to :career_type

  # Industry association - using the join table
  has_many :industry_careers, dependent: :destroy

  # SFIA Skills association
  has_many :career_sfia_skills, dependent: :destroy
  has_many :sfia_skills, through: :career_sfia_skills

  # Qualifications association
  has_many :career_qualifications, dependent: :destroy
  has_many :qualifications, through: :career_qualifications

  validates :name, :description, :salary_lower, :salary_upper, presence: true
  validates :salary_upper, comparison: { greater_than: :salary_lower }
  
  def self.ransackable_attributes(_auth_object = nil)
    %w[created_at description id name career_type salary_lower salary_upper updated_at lower_name]
  end

  ransacker :lower_name do
    Arel.sql('LOWER(name)')
  end
end
