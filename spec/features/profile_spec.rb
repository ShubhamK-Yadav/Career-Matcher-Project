# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the profile page' do
  let!(:user) { create(:normal_user, password: 'GenesysPassword1234') }
  let!(:communication_skill) { create(:sfia_skill, title: 'Communication') }
  let!(:leadership_skill) { create(:sfia_skill, title: 'Leadership') }

  let!(:mast_qualifications) { create(:masters_degree) }
  let!(:bach_qualifications) { create(:bachelors_honours_degree) }
  let!(:a_level_qualifications) { create(:a_level) }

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

    specify 'shows the profile view with options' do
      visit profile_path

      expect(page).to have_content 'Your Profile'
      expect(page).to have_link 'Edit Profile'
      expect(page).to have_link 'Change Password'
      expect(page).to have_link 'Add Skills'
    end

    specify 'I can edit my basic profile info' do
      visit '/profile/edit'

      fill_in 'Name', with: 'New Name'
      fill_in 'Location', with: 'London'
      fill_in 'Bio', with: 'Tech enthusiast.'
      click_on 'Save Profile'

      expect(page).to have_content 'Profile updated successfully!'
      expect(page).to have_content 'New Name'
      expect(page).to have_content 'London'
      expect(page).to have_content 'Tech enthusiast.'
    end

    specify 'I can add SFIA skills to my profile' do
      visit '/profile/edit_skills'

      select 'Communication', from: 'Skill'
      select 'Level 5', from: 'Level'
      click_on 'Update Skills'

      expect(page).to have_content 'Communication Level 5'
    end

    specify 'I can add multiple SFIA skills dynamically', js: true do
      visit '/profile/edit_skills'

      within all('.nested-skill').first do
        find('select[name*="sfia_skill_id"]').select 'Communication'
        find('select[name*="sfia_level"]').select 'Level 3'
      end

      click_on 'Add Another Skill'

      within all('.nested-skill').last do
        find('select[name*="sfia_skill_id"]').select 'Leadership'
        find('select[name*="sfia_level"]').select 'Level 4'
      end

      click_on 'Update Skills'

      within all('.list-group-item')[0] do
        expect(page).to have_content('Communication')
        expect(page).to have_content('Level 3')
      end

      within all('.list-group-item')[1] do
        expect(page).to have_content('Leadership')
        expect(page).to have_content('Level 4')
      end
    end

    specify 'I cannot add the same SFIA skill twice', js: true do
      visit '/profile/edit_skills'

      within all('.nested-skill')[0] do
        find('select[name*="sfia_skill_id"]').select 'Communication'
        find('select[name*="sfia_level"]').select 'Level 3'
      end

      click_on 'Add Another Skill'

      within all('.nested-skill')[1] do
        find('select[name*="sfia_skill_id"]').select 'Communication'
        find('select[name*="sfia_level"]').select 'Level 3'
      end

      click_on 'Update Skills'

      expect(page).to have_content 'Skills updated successfully!'
      expect(page).to have_content 'Communication'
      expect(page).to have_content 'Level 3'
      expect(page).to have_selector('.list-group-item', count: 1)
    end

    specify 'I can edit an existing SFIA skill', js: true do
      user.user_sfia_skills.create!(sfia_skill: communication_skill, sfia_level: 3)

      visit '/profile/edit_skills'

      within all('.nested-skill').first do
        find('select[name*="sfia_level"]').select 'Level 5'
      end

      click_on 'Update Skills'

      within all('.list-group-item')[0] do
        expect(page).to have_content('Communication')
        expect(page).to have_content('Level 5')
      end
    end

    specify 'I can remove a SFIA skill from my profile', js: true do
      user.user_sfia_skills.create!(sfia_skill: communication_skill, sfia_level: 5)

      visit '/profile/edit_skills'

      click_on 'Remove'
      click_on 'Update Skills'

      expect(page).to have_content 'Skills updated successfully!'
      expect(page).to have_content 'No SFIA skills added yet.'
    end

    specify 'I can update my password' do
      visit '/profile/edit_password'

      fill_in 'Current Password', with: 'GenesysPassword1234'
      fill_in 'New Password', with: 'GenesysPasswordPassword1234'
      fill_in 'Re-enter Password', with: 'GenesysPasswordPassword1234'

      click_on 'Update Password'

      expect(page).to have_content 'Password updated successfully!'
    end

    specify 'I cannot update password with wrong current password' do
      visit '/profile/edit_password'

      fill_in 'Current Password', with: 'wrongpassword'
      fill_in 'New Password', with: 'GenesysPasswordPassword1234'
      fill_in 'Re-enter Password', with: 'GenesysPasswordPassword1234'

      click_on 'Update Password'

      expect(page).to have_content 'Current password is invalid'
    end

    specify 'I can set my current career' do
      visit '/profile'

      click_on 'Edit Profile'
      select career.name, from: 'Current Career'
      click_button 'Save Profile'

      expect(page).to have_content 'Profile updated successfully!'
      expect(page).to have_content career.name
    end

    specify 'I can set my career goal' do
      visit '/profile'

      click_on 'Edit Profile'
      select mid_level_career.name, from: 'Career Goal'
      click_button 'Save Profile'

      expect(page).to have_content 'Profile updated successfully!'
      expect(page).to have_content mid_level_career.name
    end

    specify 'I can add Qualifications to my profile', js: true do
      visit '/profile/edit_qualifications'

      sleep_for_js

      select 'Bachelor of Honours Degree in Computer Science', from: 'Qualification'
      select 'First', from: 'Grade'
      click_on 'Update Qualifications'

      expect(page).to have_content 'Bachelor of Honours Degree in Computer Science'
      expect(page).to have_content 'First'
    end

    specify 'I can add multiple SFIA skills dynamically', js: true do
      visit '/profile/edit_qualifications'

      sleep_for_js

      within all('.nested-qualification').first do
        find('select[name*="qualification_id"]').select 'Master\'s Degree in Computer Science'
        find('select[name*="grade"]').select '2:1'
      end

      click_on 'Add Another Qualification'

      within all('.nested-qualification').last do
        find('select[name*="qualification_id"]').select 'A-Level Mathematics'
        find('select[name*="grade"]').select 'A*'
      end

      click_on 'Update Qualification'

      within all('.list-group-item')[0] do
        expect(page).to have_content('Master\'s Degree in Computer Science')
        expect(page).to have_content('2:1')
      end

      within all('.list-group-item')[1] do
        expect(page).to have_content('A-Level Mathematics')
        expect(page).to have_content('A*')
      end
    end

    specify 'I can edit an existing Qualification skill', js: true do
      user.user_qualifications.create!(qualification: mast_qualifications, grade: 60)

      visit '/profile/edit_qualifications'

      within all('.nested-qualification').first do
        find('select[name*="grade"]').select 'First'
      end

      click_on 'Update Qualifications'

      within all('.list-group-item')[0] do
        expect(page).to have_content('Master\'s Degree in Computer Science')
        expect(page).to have_content('First')
      end
    end

    specify 'I can remove a Qualification skill from my profile', js: true do
      user.user_qualifications.create!(qualification: mast_qualifications, grade: 60)

      visit '/profile/edit_qualifications'

      click_on 'Remove'
      click_on 'Update Qualifications'

      expect(page).to have_content 'Qualifications updated successfully!'
      expect(page).to have_content 'No qualifications added yet.'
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
