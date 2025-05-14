# frozen_string_literal: true

require 'rails_helper'

RSpec.feature 'User paths authentication' do
  specify 'I cannot access user profile without logging in' do
    visit 'users/profile'

    expect(page).to have_content('You need to sign in or sign up before continuing.')
  end
end

RSpec.feature 'User paths authorisation' do
  let!(:normal_user) { User.create(email: 'test@example.com', password: 'passwordF123#') }
  let!(:normal_user2) { User.create(email: 'test2@example.com', password: 'passwordF123#') }
  let!(:software_developer_type) { FactoryBot.create(:software_developer_type) }
  let!(:career) { FactoryBot.create(:career, career_type: software_developer_type) }
  let!(:mid_level_career) { FactoryBot.create(:mid_level_career, career_type: software_developer_type) }
  let!(:programming_skill) { FactoryBot.create(:programming_skill) }

  specify 'I cannot access common user paths as normal user' do
    visit 'users/new_user'
    expect(page).not_to have_content('New User')

    visit search_users_path
    expect(page).not_to have_content('User Management')

    login_as normal_user

    visit 'users'
    expect(page).to have_content('You are not authorized to access this page.')

    visit 'users/new_user'
    expect(page).not_to have_content('New User')
  end

  specify 'I cannot edit users data' do
    login_as normal_user
    visit "/users/#{normal_user2.id}/edit"
    expect(page).to have_content('You are not authorized to access this page.')
  end

  specify 'I cannot create a new career type as a normal user' do
    login_as normal_user
    visit '/career_types/new'
    expect(page).to have_content('You are not authorized to access this page.')
  end

  specify 'I cannot access the career type page as a normal user' do
    login_as normal_user
    visit '/career_types'
    expect(page).to have_content('You are not authorized to access this page.')
  end

  specify 'I cannot edit a career type as a normal user' do
    login_as normal_user
    visit "/career_types/#{software_developer_type.id}/edit"
    expect(page).to have_content('You are not authorized to access this page.')
  end

  specify 'I can access the sfia skills page as a normal user' do
    login_as normal_user
    visit '/sfia_skills'
    expect(page).to have_content('SFIA Skills Directory')
    expect(page).to_not have_content('Delete')
    expect(page).to_not have_content('Edit')
  end

  specify 'I cannot edit a sfia skill as a normal user' do
    login_as normal_user
    visit "/sfia_skills/#{programming_skill.id}/edit"
    expect(page).to have_content('You are not authorized to access this page.')
  end

  specify 'I cannot access the interests page as a normal user' do
    login_as normal_user
    visit '/interests'
    expect(page).to have_content('You are not authorized to access this page.')
  end
end

RSpec.feature 'User paths securities' do
  let!(:normal_user) { User.create(email: 'test@example.com', password: 'passwordF123#') }

  it 'escapes script tags to prevent XSS' do
    visit new_user_session_path

    fill_in 'Email', with: '<script>alert("XSS")</script>'
    save_and_open_page
    fill_in 'Password', with: '<script>alert("XSS")</script>'
    click_button 'Log in'

    expect(page).not_to have_selector('script', text: 'alert("XSS")', visible: false)
  end

  it 'does not allow SQL injection in search' do
    visit new_user_session_path

    fill_in 'Email', with: '\'OR 1=1 --'
    fill_in 'Password', with: '\'OR 1=1 --'
    click_button 'Log in'

    expect(page).not_to have_content('Signed in successfully.')
  end
end
