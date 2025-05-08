# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting registration as a user -' do
  let!(:plan) { FactoryBot.create(:plan) }
  let!(:interest) { FactoryBot.create(:interest, plan: plan, journey: %w[a b c]) }

  after do
    Interest.delete_all
    Plan.delete_all
    User.delete_all
  end

  context 'As a visitor' do
    specify 'I cannot view the list of interests as visitors' do
      visit interests_path
      expect(page).to have_content 'You need to sign in'
    end
  end
end

