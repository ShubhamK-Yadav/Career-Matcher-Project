# frozen_string_literal: true

require 'rails_helper'

RSpec.feature 'Choosing a plan' do
  let!(:plan) { FactoryBot.create(:plan) }
  specify 'I can access the plans page' do
    visit '/'
    click_on 'Pricing'
    expect(page).to have_content 'Pricing'
  end

  #   specify 'I can register interest on a plan' do
  #     visit '/'
  #     click_on 'Pricing'

  #     expect(page).to have_content
  #   end
end
