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

  specify 'I cannot access common user paths as normal user' do
    visit 'users/create_user'
    expect(page).not_to have_content('User was successfully created.')

    visit 'users/new_user'
    expect(page).not_to have_content('New User')

    visit search_users_path
    expect(page).not_to have_content('User Management')

    login_as normal_user

    visit 'users/create_user'
    expect(page).not_to have_content('User was successfully created.')

    visit 'users/new_user'
    expect(page).not_to have_content('New User')

    visit search_users_path
    expect(page).not_to have_content('User Management')
  end
end

RSpec.feature 'User paths securities' do
  let!(:normal_user) { User.create(email: 'test@example.com', password: 'passwordF123#') }

  it 'escapes script tags to prevent XSS' do
    visit new_user_session_path

    fill_in 'Email', with: '<script>alert("XSS")</script>'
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
