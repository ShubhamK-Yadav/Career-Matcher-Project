# frozen_string_literal: true

require 'rails_helper'

RSpec.feature 'Practice project paths authorisation' do
  let!(:normal_user) { User.create(email: 'test@example.com', password: 'passwordF123#') }

  before do
    login_as normal_user
  end

  specify 'I cannot access certain certificate paths as normal user' do
    visit new_practice_project_path
    expect(page).not_to have_content('New Certificate')

    login_as normal_user

    visit new_practice_project_path
    expect(page).not_to have_content('New Certificate')
  end
end

RSpec.feature 'Practice project paths securities' do
  let!(:normal_user) { User.create(email: 'test@example.com', password: 'passwordF123#') }
  let!(:practice_project) { FactoryBot.create(:practice_project) }

  before do
    login_as normal_user
  end

  it 'escapes script tags to prevent XSS' do
    visit practice_projects_path

    fill_in 'search_search_field', with: '<script>alert("XSS")</script>'
    click_button 'Search'

    expect(page).not_to have_selector('script', text: 'alert("XSS")', visible: false)
  end

  it 'does not allow SQL injection in search' do
    visit practice_projects_path

    fill_in 'search_search_field', with: '\'OR 1=1 --'
    click_button 'Search'

    within(:css, '.card-body') do
      expect(page).not_to have_content(practice_project.name)
    end
  end
end
