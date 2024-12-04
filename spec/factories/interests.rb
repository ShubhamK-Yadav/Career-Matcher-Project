# frozen_string_literal: true

# == Schema Information
#
# Table name: interests
#
#  id         :bigint           not null, primary key
#  country    :string
#  email      :string
#  journey    :string           is an Array
#  name       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  plan_id    :bigint           not null
#
# Indexes
#
#  index_interests_on_plan_id  (plan_id)
#
# Foreign Keys
#
#  fk_rails_...  (plan_id => plans.id)
#
FactoryBot.define do
  factory :interest do
    name { 'Test Interest Name' }
    email { 'TestInterestEmail@gmail.com' }
    country { 'GB' }
    association :plan
    journey { [] }
  end
end
