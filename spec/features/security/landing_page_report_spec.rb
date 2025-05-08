# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'View Reports:' do
  let!(:plan) { FactoryBot.create(:plan) }
  let!(:interest1) { FactoryBot.create(:interest, plan: plan, country: 'GB') }

  after do
    Interest.delete_all
    Plan.delete_all
    User.delete_all
  end

  context 'When having no permission' do
    let!(:normal_user) { FactoryBot.create(:normal_user) }
    let!(:owner) { FactoryBot.create(:owner) }

    specify 'I cannot view the report information as a visitor' do
      visit '/'

      within('.navbar') do
        expect(page).to_not have_content 'Reports'
        expect(page).to_not have_content 'Users'
      end

      visit reports_path
      expect(page).to_not have_content 'Registered Interests'

      visit users_path
      expect(page).to_not have_content 'User'
    end

    specify 'I cannot view report users information as a product owner' do
      login_as owner
      visit '/'
      expect(page).to_not have_content 'Reports'

      visit reports_path

      expect(page).to have_content 'You are not authorized to access this page.'
    end
  end
end

