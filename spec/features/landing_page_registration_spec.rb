# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting registration as a user -' do # rubocop:disable Metrics/BlockLength
  let!(:plan) { FactoryBot.create(:plan) }
  let!(:interest) { FactoryBot.create(:interest, plan: plan, journey: %w[a b c]) }

  after do
    Interest.delete_all
    Plan.delete_all
    User.delete_all
  end

  context 'As a visitor' do # rubocop:disable Metrics/BlockLength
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

    specify 'If I register my interest and it fails it tells me' do
      allow_any_instance_of(Interest).to receive(:valid?).and_return(false)

      visit landing_page_pricing_path

      expect(page).to have_content 'Pricing Plans'

      click_on 'Register Interest'

      within(:css, 'form') do
        fill_in id: 'interest_name', with: 'Test Full Name'
        fill_in id: 'interest_email', with: 'TestEmail@gmail.com'
        select 'United Kingdom', from: 'interest[country]'

        click_on 'Submit Interest'
      end

      expect(page).to_not have_content 'Thank you for registering your interest! We will contact you soon.'
    end

    specify 'I cannot view the list of interests as visitors' do
      visit interests_path
      expect(page).to have_content 'You need to sign in'
    end
  end

  context 'As a product owner' do
    let!(:owner) { FactoryBot.create(:owner) }

    before do
      login_as owner
      visit interests_path
    end

    specify 'I can see the current registrations and their information' do
      Interest.all.each do |i|
        expect(page).to have_content i.name
        expect(page).to have_content i.email
        expect(page).to have_content ISO3166::Country[i.country].common_name
        expect(page).to have_content Plan.find(i.plan_id).name
      end
    end
    specify 'I can see the journey for each registration' do
      Interest.all.each do |i|
        within('tr', text: i.email) do
          click_on 'Show Journey'

          expect(page).to have_content i.journey.join(' -> ')
        end
      end
    end
  end
end
