# frozen_string_literal: true

# == Schema Information
#
# Table name: careers
#
#  id           :bigint           not null, primary key
#  description  :text
#  name         :string
#  salary_lower :integer
#  salary_upper :integer
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  industry_id  :bigint           not null
#
# Indexes
#
#  index_careers_on_industry_id  (industry_id)
#
# Foreign Keys
#
#  fk_rails_...  (industry_id => industries.id)
#
class Career < ApplicationRecord
  belongs_to :industry

  validates :name, :description, :salary_lower, :salary_upper, presence: true
  validates :salary_upper, comparison: { greater_than: :salary_lower }

  scope :filter_by_name, lambda { |name|
    where('name ILIKE ?', "#{sanitize_sql_like(name)}%") if name.present?
  }

  scope :filter_by_industry, lambda { |industry_id|
    where(industry_id: industry_id.to_i) if industry_id.present?
  }

  scope :filter_by_salary, lambda { |salary|
    where('? BETWEEN salary_lower AND salary_upper', salary.to_i) if salary.present?
  }

  scope :filter_by_salary_range, lambda { |min_salary, max_salary|
    if min_salary.present? && max_salary.present?
      where('salary_lower <= ? AND salary_upper >= ?', max_salary.to_i, min_salary.to_i)
    elsif min_salary.present?
      where('salary_upper >= ?', min_salary.to_i)
    elsif max_salary.present?
      where('salary_lower <= ?', max_salary.to_i)
    end
  }

  def self.filtered_by(params)
    filter_by_name(params[:name])
      .filter_by_industry(params[:industry_id])
      .filter_by_salary(params[:salary])
      .filter_by_salary_range(params[:min_salary], params[:max_salary])
  end
end
