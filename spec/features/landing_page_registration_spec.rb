# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting registration as a user -' do # rubocop:disable Metrics/BlockLength
  let!(:plan) { FactoryBot.create(:plan) }
  let!(:interest) { FactoryBot.create(:interest, plan: plan) }

  context 'As a visitor' do
    specify 'I can register my interest' do
      visit landing_page_pricing_path

      expect(page).to have_content 'Pricing Plans'

      click_on 'Register Interest'

      within(:css, 'form') do
        fill_in id: 'interest_name', with: 'Test Full Name'
        fill_in id: 'interest_email', with: 'TestEmail@gmail.com'
        select 'United Kingdom', from: 'interest[country]'

        click_on 'Submit Interest'
      end

      expect(page).to have_content 'Thank you for registering your interest! We will contact you soon.'
    end

    specify 'I cannot view the list of interests as visitors' do
      visit interests_path
      expect(page).to have_content 'You need to sign in'
    end
  end

  context 'As a product owner' do
    specify 'I can view interests of visitors' do
      login_as FactoryBot.create(:user, role: 2)

      visit interests_path

      expect(page).to have_content 'Registered Interests'
      expect(page).to have_content 'Test Interest Name'
      expect(page).to have_content 'TestInterestEmail@gmail.com'
      expect(page).to have_content plan.name
    end
  end
end
