# frozen_string_literal: true

# == Schema Information
#
# Table name: careers
#
#  id           :bigint           not null, primary key
#  description  :text
#  industry     :string
#  name         :string
#  salary_lower :integer
#  salary_upper :integer
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#
class Career < ApplicationRecord
  validates :name, :description, :industry, :salary_lower, :salary_lower, presence: true
  validates :salary_upper, comparison: { greater_than: :salary_lower }
  def self.ransackable_attributes(_auth_object = nil)
    %w[created_at description id industry name salary_lower salary_upper updated_at lower_name]
  end

  ransacker :lower_name do
    Arel.sql('LOWER(name)')
  end
end
