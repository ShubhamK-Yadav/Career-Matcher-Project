# frozen_string_literal: true

require 'rails_helper'

RSpec.feature 'User Registration' do
  specify 'I can sign up with valid details' do
    visit 'users/sign_up'
    fill_in 'Email', with: 'test@example.com'
    fill_in 'Password', with: 'passwordF123#'
    fill_in 'Password confirmation', with: 'passwordF123#'
    click_button 'Sign up'

    expect(page).to have_content('Welcome! You have signed up successfully.')
  end

  specify 'I can not sign up with invalid details' do
    visit 'users/sign_up'
    fill_in 'Email', with: 'invalid_email@mail.com'
    fill_in 'Password', with: 'pass'
    fill_in 'Password confirmation', with: 'pass'
    click_button 'Sign up'

    expect(page).to have_content('Password is too short')
  end
end

RSpec.feature 'User Login' do
  let!(:user) { User.create(email: 'test@example.com', password: 'passwordF123#') }

  specify 'I can log in with valid credentials' do
    visit 'users/sign_in'
    fill_in 'Email', with: 'test@example.com'
    fill_in 'Password', with: 'passwordF123#'
    click_button 'Log in'

    expect(page).to have_content('Signed in successfully')
  end

  specify 'I can not log in with invalid credentials' do
    visit 'users/sign_in'
    fill_in 'Email', with: 'test@example.com'
    fill_in 'Password', with: 'wrong_password'
    click_button 'Log in'

    expect(page).to have_content('Invalid Email or password.')
  end
end

RSpec.feature 'User Logout' do
  let!(:user) { User.create(email: 'test@example.com', password: 'passwordF123#') }

  specify 'I can log out successfully' do
    visit 'users/sign_in'
    fill_in 'Email', with: 'test@example.com'
    fill_in 'Password', with: 'passwordF123#'
    click_button 'Log in'

    find('button', text: 'test@example.com').click
    click_link 'Log out'

    expect(page).to have_content('Signed out successfully.')
  end
end

RSpec.feature 'User Password Reset' do
  let!(:user) { User.create(email: 'test@example.com', password: 'passwordF123#') }

  specify 'I can request a password reset' do
    visit 'users/password/new'
    fill_in 'Email', with: 'test@example.com'
    click_button 'Send me reset password instructions'

    expect(page).to have_content(
      'If your email address exists in our database, you will receive a password ' \
      'recovery link at your email address in a few minutes.'
    )
  end

  specify 'I can reset my password with a valid token' do
    # Generate a reset password token
    token, hash = Devise.token_generator.generate(User, :reset_password_token)
    user.reset_password_token = hash
    user.reset_password_sent_at = Time.now.utc
    user.save!

    # Visit the reset password page with the token
    visit "users/password/edit?reset_password_token=#{token}"
    fill_in 'New password', with: 'newPasswordF123#'
    fill_in 'Confirm new password', with: 'newPasswordF123#'
    click_button 'Change my password'

    expect(page).to have_content('Your password has been changed successfully.')
  end

  specify 'I cannot reset my password with an invalid token' do
    visit 'users/password/edit?reset_password_token=invalid_token'
    fill_in 'New password', with: 'newPasswordF123#'
    fill_in 'Confirm new password', with: 'newPasswordF123#'
    click_button 'Change my password'

    expect(page).to have_content('Reset password token is invalid')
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
    select 'normal', from: 'Role'
    click_button 'Save'

    expect(page).to have_content('User was successfully created.')
  end

  specify 'I can create a new normal user and if it fails it will tell me' do
    allow_any_instance_of(User).to receive(:valid?).and_return(false)

    login_as owner

    visit 'users/new_user'

    fill_in 'Email', with: 'testnormal@example.com'
    fill_in 'Password', with: 'passwordF123#'
    select 'normal', from: 'Role'
    click_button 'Save'

    expect(page).to_not have_content('User was successfully created.')
  end

  specify 'I can create a new reporter user' do
    login_as owner

    visit 'users/new_user'

    fill_in 'Email', with: 'testreporter@example.com'
    fill_in 'Password', with: 'passwordF123#'
    select 'reporter', from: 'Role'
    click_button 'Save'

    expect(page).to have_content('User was successfully created.')
  end

  specify 'I can create a new product owner user' do
    login_as owner

    visit 'users/new_user'

    fill_in 'Email', with: 'testowner@example.com'
    fill_in 'Password', with: 'passwordF123#'
    select 'product_owner', from: 'Role'
    click_button 'Save'

    expect(page).to have_content('User was successfully created.')
  end

  specify 'I can change a normal user to a reporter user' do
    login_as owner

    visit 'users/new_user'

    fill_in 'Email', with: 'normal_user@example.com'
    fill_in 'Password', with: 'passwordF123#'
    select 'normal', from: 'Role'
    click_button 'Save'

    row = find('tr', text: 'normal_user@example.com')
    within(row) do
      click_link 'Edit'
    end

    select 'reporter', from: 'Role'
    click_button 'Save'

    within(row) do
      expect(page).to have_content('reporter')
    end
  end

  specify 'I can change a normal user to a product owner user' do
    login_as owner

    visit 'users/new_user'

    fill_in 'Email', with: 'normal_user@example.com'
    fill_in 'Password', with: 'passwordF123#'
    select 'normal', from: 'Role'
    click_button 'Save'

    row = find('tr', text: 'normal_user@example.com')
    within(row) do
      click_link 'Edit'
    end

    select 'product_owner', from: 'Role'
    click_button 'Save'

    within(row) do
      expect(page).to have_content('product_owner')
    end
  end

  specify 'I can change a normal user to a product owner user and if it fails it tells me' do
    login_as owner

    visit 'users/new_user'

    fill_in 'Email', with: 'normal_user@example.com'
    fill_in 'Password', with: 'passwordF123#'
    select 'normal', from: 'Role'
    click_button 'Save'

    allow_any_instance_of(User).to receive(:valid?).and_return(false)

    row = find('tr', text: 'normal_user@example.com')
    within(row) do
      click_link 'Edit'
    end

    select 'product_owner', from: 'Role'
    click_button 'Save'

    expect(page).to have_content 'Editing User'
  end

  specify 'I can delete a user', js: true do
    login_as owner

    visit 'users/new_user'

    fill_in 'Email', with: 'normal_user@example.com'
    fill_in 'Password', with: 'passwordF123#'
    select 'normal', from: 'Role'
    click_button 'Save'

    expect(page).to have_content('normal_user@example.com')

    row = find('tr', text: 'normal_user@example.com')
    within(row) do
      click_link 'Destroy'
    end

    page.driver.browser.switch_to.alert.accept

    expect(page).not_to have_content('normal_user@example.com')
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
