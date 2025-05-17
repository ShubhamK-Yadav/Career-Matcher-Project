# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Performance Test' do
  it 'measures performance of ranked career match' do
    user = FactoryBot.create(:user)
    software_developer_type = FactoryBot.create(:software_developer_type)
    FactoryBot.create_list(:career_special, 100, career_type: software_developer_type)
    FactoryBot.create_list(:user_sfia_skill, 50, user: user)

    expect do
      matcher = CareerMatcherService.new(user)
      matcher.ranked_matches(min_percent: 40)
    end.to perform_under(3).sec
  end

  it 'measures performance of ranked career match' do
    user = FactoryBot.create(:user)
    software_developer_type = FactoryBot.create(:software_developer_type)
    FactoryBot.create_list(:career_special, 100, career_type: software_developer_type)
    FactoryBot.create_list(:user_sfia_skill, 50, user: user)

    expect do
      matcher = CareerMatcherService.new(user)
      matcher.at_least_one_matches
    end.to perform_under(3).sec
  end
end
