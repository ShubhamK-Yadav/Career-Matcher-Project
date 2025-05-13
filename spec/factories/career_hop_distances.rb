# frozen_string_literal: true

FactoryBot.define do
  factory :career_hop_distance do
    association :career_a, factory: :career
    association :career_b, factory: :career
    hop_distance { 1 }
  end
end
