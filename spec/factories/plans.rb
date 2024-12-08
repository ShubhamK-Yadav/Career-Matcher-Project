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
FactoryBot.define do
  factory :plan do
    name { 'Test Plan' }
    cost_per_month { 1 }
    max_users { 1 }
  end
end
