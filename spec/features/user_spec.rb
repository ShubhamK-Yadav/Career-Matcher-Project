require 'rails_helper'

RSpec.feature "User Registration" do

    specify "I can sign up with valid details" do
      visit 'users/sign_up'
      fill_in "Email", with: "test@example.com"
      fill_in "Password", with: "passwordF123#"
      fill_in "Password confirmation", with: "passwordF123#"
      click_button "Sign up"
  
      expect(page).to have_content("Welcome! You have signed up successfully.")
    end
  
    specify "I can not sign up with invalid details" do
      visit 'users/sign_up'
      fill_in "Email", with: "invalid_email@mail.com"
      fill_in "Password", with: "pass"
      fill_in "Password confirmation", with: "pass"
      click_button "Sign up"
  
      expect(page).to have_content("Password is too short")
    end
  end

  RSpec.feature "User Login" do
    let!(:user) { User.create(email: "test@example.com", password: "passwordF123#") }
  
    specify "I can log in with valid credentials" do
      visit 'users/sign_in'
      fill_in "Email", with: "test@example.com"
      fill_in "Password", with: "passwordF123#"
      click_button "Log in"
  
      expect(page).to have_content("Signed in successfully")
    end
  
    specify "I can not log in with invalid credentials" do
      visit 'users/sign_in'
      fill_in "Email", with: "test@example.com"
      fill_in "Password", with: "wrong_password"
      click_button "Log in"
  
      expect(page).to have_content("Invalid Email or password.")
    end
  end

  RSpec.feature "User Logout" do
    let!(:user) { User.create(email: "test@example.com", password: "passwordF123#") }
  
    specify "I can log out successfully" do
      visit 'users/sign_in'
      fill_in "Email", with: "test@example.com"
      fill_in "Password", with: "passwordF123#"
      click_button "Log in"
      
      find('a', text: "test@example.com").click

      click_link "Log out"
  
      expect(page).to have_content("Signed out successfully.")
    end
  end