# frozen_string_literal: true

# == Schema Information
#
# Table name: plans
#
#  id             :bigint           not null, primary key
#  cost_per_month :integer
#  discount       :integer
#  max_users      :integer
#  name           :string
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
class Plan < ApplicationRecord
  has_and_belongs_to_many :features

  def discount_positive?
    discount.present? && discount.positive?
  end
end
