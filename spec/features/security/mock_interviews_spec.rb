# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Mock interviews authentication' do
  context 'As a non logged in user' do
    specify 'I cannot access the Mock Interviews page' do
      visit mock_interviews_path
      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end
  end
end

RSpec.feature 'Mock interviews securities' do
  let!(:normal_user) { User.create(email: 'test@example.com', password: 'passwordF123#') }
  let!(:interview_question) { FactoryBot.create(:interview_question) }

  before do
    login_as normal_user
  end

  it 'escapes script tags to prevent XSS' do
    visit '/'
    click_on 'Training'
    click_on 'Mock Interviews'

    click_button 'Create New Mock Interview'

    fill_in 'Your reply...', with: '<script>alert("XSS")</script>'
    click_button 'Reply'

    expect(page).not_to have_selector('script', text: 'alert("XSS")', visible: false)
  end

  it 'does not allow SQL injection' do
    visit '/'
    click_on 'Training'
    click_on 'Mock Interviews'

    click_button 'Create New Mock Interview'

    fill_in 'Your reply...', with: '\'OR 1=1 --'
    click_button 'Reply'

    expect(page).to have_content('\'OR 1=1 --')
  end
end
