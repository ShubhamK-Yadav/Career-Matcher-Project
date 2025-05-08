# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the profile page' do
  let!(:user) { create(:normal_user, password: 'GenesysPassword1234') }
  let!(:communication_skill) { create(:sfia_skill, title: 'Communication') }
  let!(:leadership_skill) { create(:sfia_skill, title: 'Leadership') }

  let!(:software_developer_type) { FactoryBot.create(:software_developer_type) }
  let!(:career) { FactoryBot.create(:career, career_type: software_developer_type) }
  let!(:mid_level_career) { FactoryBot.create(:mid_level_career, career_type: software_developer_type) }

  context 'As a non logged in user' do
    specify 'I cannot access the profile page' do
      visit '/profile'

      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end
  end

  context 'As a normal user' do
    before do
      login_as user
    end
    
    specify 'I cannot update password with wrong current password' do
      visit '/profile/edit_password'

      fill_in 'Current Password', with: 'wrongpassword'
      fill_in 'New Password', with: 'GenesysPasswordPassword1234'
      fill_in 'Re-enter Password', with: 'GenesysPasswordPassword1234'

      click_on 'Update Password'

      expect(page).to have_content 'Current password is invalid'
    end
  end

  context 'Security and access control' do
    let!(:user) { FactoryBot.create(:normal_user) }

    specify 'I cannot access another user\'s profile page' do
      login_as user
      visit "/users/#{user.id}/edit"

      expect(page).to have_content 'You are not authorized to access this page.'
    end
  end
end

