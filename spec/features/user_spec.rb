# frozen_string_literal: true

require 'rails_helper'

RSpec.feature 'User Registration' do
  specify 'I can sign up with valid details' do
    visit 'users/sign_up'
    fill_in 'Email', with: 'test@example.com'
    fill_in 'Password', with: 'passwordF123#'
    fill_in 'Password confirmation', with: 'passwordF123#'
    click_button 'Sign Up'

    expect(page).to have_content('Welcome! Please take a moment to complete your profile so we can tailor your experience.') # rubocop:disable Layout/LineLength
  end

  specify 'I can not sign up with invalid details' do
    visit 'users/sign_up'
    fill_in 'Email', with: 'invalid_email@mail.com'
    fill_in 'Password', with: 'pass'
    fill_in 'Password confirmation', with: 'pass'
    click_button 'Sign Up'

    expect(page).to have_content(
      'Password has previously appeared in a data breach and should never be used. ' \
      'Please choose something harder to guess., is too short (minimum is 12 characters), ' \
      'Password must contain at least one number, and Password must contain at least one uppercase letter'
    )
  end
end

RSpec.feature 'User Login' do
  let!(:user) { User.create(email: 'test@example.com', password: 'passwordF123#') }

  specify 'I can log in with valid credentials' do
    visit 'users/sign_in'
    fill_in 'Email', with: 'test@example.com'
    fill_in 'Password', with: 'passwordF123#'
    click_button 'Log In'

    expect(page).to have_content('Signed in successfully')
  end

  specify 'I can not log in with invalid credentials' do
    visit 'users/sign_in'
    fill_in 'Email', with: 'test@example.com'
    fill_in 'Password', with: 'wrong_password'
    click_button 'Log In'

    expect(page).to have_content('Invalid Email or password.')
  end
end

RSpec.feature 'User Logout' do
  let!(:user) { User.create(email: 'test@example.com', password: 'passwordF123#') }

  specify 'I can log out successfully' do
    visit 'users/sign_in'
    fill_in 'Email', with: 'test@example.com'
    fill_in 'Password', with: 'passwordF123#'
    click_button 'Log In'

    find('li', text: 'test@example.com').click

    click_link 'Log out'

    expect(page).to have_content('Signed out successfully.')
  end
end

RSpec.feature 'Product Owner' do
  let!(:owner) { FactoryBot.create(:owner) }
  let!(:normal_user1) { FactoryBot.create(:normal_user, email: 'aa@sheffield.ac.uk') }
  let!(:normal_user2) { FactoryBot.create(:normal_user, email: 'zz@sheffield.ac.uk') }

  specify 'I can create a new normal user' do
    login_as owner

    visit 'users/new_user'

    fill_in 'Email', with: 'testnormal@example.com'
    fill_in 'Password', with: 'passwordF123#'
    select 'Normal', from: 'Role'
    click_button 'New User'

    expect(page).to have_content('User was successfully created.')
  end

  specify 'I can create a new normal user and if it fails it will tell me' do
    allow_any_instance_of(User).to receive(:valid?).and_return(false)

    login_as owner

    visit 'users/new_user'

    fill_in 'Email', with: 'testnormal@example.com'
    fill_in 'Password', with: 'passwordF123#'
    select 'Normal', from: 'Role'
    click_button 'New User'

    expect(page).to_not have_content('User was successfully created.')
  end

  specify 'I can create a new reporter user' do
    login_as owner

    visit 'users/new_user'

    fill_in 'Email', with: 'testreporter@example.com'
    fill_in 'Password', with: 'passwordF123#'
    select 'Reporter', from: 'Role'
    click_button 'New User'

    expect(page).to have_content('User was successfully created.')
  end

  specify 'I can create a new product owner user' do
    login_as owner

    visit 'users/new_user'

    fill_in 'Email', with: 'testowner@example.com'
    fill_in 'Password', with: 'passwordF123#'
    select 'Product Owner', from: 'Role'
    click_button 'New User'

    expect(page).to have_content('User was successfully created.')
  end

  specify 'I can change a normal user to a reporter user' do
    login_as owner

    visit 'users/new_user'

    fill_in 'Email', with: 'normal_user@example.com'
    fill_in 'Password', with: 'passwordF123#'
    select 'Normal', from: 'Role'
    click_button 'New User'

    row = find('tr', text: 'normal_user@example.com')
    within(row) do
      click_link 'Edit'
    end

    select 'Reporter', from: 'Role'
    click_button 'Update User'

    within(row) do
      expect(page).to have_content('Reporter')
    end
  end

  specify 'I can change a normal user to a product owner user' do
    login_as owner

    visit 'users/new_user'

    fill_in 'Email', with: 'normal_user@example.com'
    fill_in 'Password', with: 'passwordF123#'
    select 'Normal', from: 'Role'
    click_button 'New User'

    row = find('tr', text: 'normal_user@example.com')
    within(row) do
      click_link 'Edit'
    end

    select 'Product Owner', from: 'Role'
    click_button 'Update User'

    within(row) do
      expect(page).to have_content('Product Owner')
    end
  end

  specify 'I can change a normal user to a product owner user and if it fails it tells me' do
    login_as owner

    visit 'users/new_user'

    fill_in 'Email', with: 'normal_user@example.com'
    fill_in 'Password', with: 'passwordF123#'
    select 'Normal', from: 'Role'
    click_button 'New User'

    allow_any_instance_of(User).to receive(:valid?).and_return(false)

    row = find('tr', text: 'normal_user@example.com')
    within(row) do
      click_link 'Edit'
    end

    select 'Product Owner', from: 'Role'
    click_button 'Update User'

    expect(page).to have_content 'Edit User'
  end

  specify 'I can delete a user', js: true do
    login_as owner

    # Wait for and visit the users page
    visit users_path
    expect(page).to have_selector('table', wait: 2)

    # Wait for and click the Destroy link for the user
    expect(page).to have_link('Delete', wait: 2)
    accept_confirm do
      click_link 'Delete'
    end

    # Wait for the user to be removed from the table
    expect(page).not_to have_content(normal_user1.email, wait: 2)
  end

  specify 'I can delete a user', js: true do
    login_as owner

    visit users_path

    fill_in 'Email', with: normal_user1.email
    click_on 'Search'

    expect(page).to have_content normal_user1.email
    expect(page).to_not have_content normal_user2.email
  end
end
