# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'View Reports:' do # rubocop:disable Metrics/BlockLength
  let!(:plan) { FactoryBot.create(:plan) }
  let!(:interest1) { FactoryBot.create(:interest, plan: plan, country: 'GB') }
  after do
    Interest.delete_all
    Plan.delete_all
    User.delete_all
  end

  context 'When having no permission' do
    let!(:normal_user) { FactoryBot.create(:normal_user) }
    specify 'I cannot view the users information as a visitor' do
      visit '/'

      within('.navbar') do
        expect(page).to_not have_content('Interests')
        expect(page).to_not have_content('Users')
      end

      visit interests_path
      expect(page).to_not have_content 'Registered Interests'
    end
    specify 'I cannot view the users information as a visitor' do
      login_as normal_user

      visit '/'

      within('.navbar') do
        expect(page).to_not have_content('Interests')
        expect(page).to_not have_content('Users')
      end

      visit interests_path
      expect(page).to_not have_content 'Registered Interests'
    end
  end

  context 'When logged in as a reporter' do # rubocop:disable Metrics/BlockLength
    let!(:reporter) { FactoryBot.create(:reporter) }
    let!(:owner) { FactoryBot.create(:owner) }

    before do
      login_as reporter
      visit reports_path
    end

    specify 'I can view the reports' do
      expect(page).to have_content 'Reports'
    end
    specify 'I can view the number of registrations in the last time frame' do
      interests_last_week = Interest.where('created_at >= ?', DateTime.now - 1.weeks).size
      interests_last_six_months = Interest.where('created_at >= ?', DateTime.now - 6.months).size
      interests_last_twelve_months = Interest.where('created_at >= ?', DateTime.now - 12.months).size

      expect(page).to have_content "In the last week we had: #{interests_last_week} registrations"
      expect(page).to have_content "In the last six months we had: #{interests_last_six_months} registrations"
      expect(page).to have_content "In the last 12 months we had: #{interests_last_twelve_months} registrations"
    end

    specify 'I can view the number of registrations for each plan' do
      plan_interest_count = Interest.where('plan_id = ?', plan).count

      within('table', text: 'Plans') do
        expect(page).to have_content plan.name
        expect(page).to have_content plan_interest_count
      end
    end

    specify 'I can view the interest locations' do
      expect(page).to have_content 'United Kingdom'
    end

    specify 'I can see the number of times a feature has been shared' do
      Feature.all.each do |f|
        expect(page).to have_content(f.name)
        expect(page).to have_content(f.visits)
      end
    end

    specify 'I can see the number of visits for each feature' do
      Feature.all.each do |f|
        expect(page).to have_content(f.name)
        expect(page).to have_content(f.visits)
      end
    end

    specify 'I can see the number of times the landing page has been visited' do
      visits_last_week = GeolocationVisit.where('created_at >= ?', DateTime.now - 1.weeks).size
      visits_last_six_months = GeolocationVisit.where('created_at >= ?', DateTime.now - 6.months).size
      visits_last_twelve_months = GeolocationVisit.where('created_at >= ?', DateTime.now - 12.months).size

      expect(page).to have_content "In the last week we had: #{visits_last_week} visits"
      expect(page).to have_content "In the last six months we had: #{visits_last_six_months} visits"
      expect(page).to have_content "In the last 12 months we had: #{visits_last_twelve_months} visits"
    end

    specify 'I can see the number of visits for each geolocation' do
      GeolocationVisit.all.each do |g|
        within('table', text: 'Geolocation Visits') do
          expect(page).to have_content ISO3166::Country[g.country].common_name
          extend(page).to have_content g.visits
        end
      end
    end
  end
end
