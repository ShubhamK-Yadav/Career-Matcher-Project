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
end
