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
#  industry_id    :bigint           not null
#
# Indexes
#
#  index_careers_on_career_type_id  (career_type_id)
#  index_careers_on_industry_id     (industry_id)
#  index_careers_on_level           (level)
#
# Foreign Keys
#
#  fk_rails_...  (career_type_id => career_types.id)
#  fk_rails_...  (industry_id => industries.id)
#
class Career < ApplicationRecord
  belongs_to :industry
  has_many :career_sfia_skills, dependent: :destroy
  has_many :sfia_skills, through: :career_sfia_skills

  has_many :career_qualifications, dependent: :destroy
  has_many :qualifications, through: :career_qualifications

  validates :name, :description, :salary_lower, :salary_upper, presence: true
  validates :salary_upper, comparison: { greater_than: :salary_lower }
  def self.ransackable_attributes(_auth_object = nil)
    %w[created_at description id industry name salary_lower salary_upper updated_at lower_name]
  end

  ransacker :lower_name do
    Arel.sql('LOWER(name)')
  end
end
