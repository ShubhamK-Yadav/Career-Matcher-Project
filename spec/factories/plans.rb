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
    cost_per_month { 10 }
    max_users { 1 }
    discount { 10 }

    trait :plan1 do
      name { 'Test Plan 1' }
    end

    trait :plan2 do
      name { 'Test Plan 2' }
      discount { 0 }
    end
  end
end
