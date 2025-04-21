# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the qualifications page' do
  let!(:qualification1) { create(:qualification, title: 'BSc Computer Science', prefix: 'BSc') }
  let!(:qualification2) { create(:qualification, title: 'MSc Software Engineering', prefix: 'MSc') }

  context 'As a non-logged-in user' do
    specify 'I cannot access the qualifications page' do
      visit '/qualifications'
      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end
  end

  context 'As a normal user' do
    let!(:normal_user) { create(:normal_user) }

    before do
      login_as normal_user
    end

    specify 'I cannot access the qualifications page' do
      visit '/qualifications'
      expect(page).to have_content 'You are not authorized to access this page.'
    end

    specify 'I cannot access individual qualification pages' do
      visit "/qualifications/#{qualification1.id}"
      expect(page).to have_content 'You are not authorized to access this page.'
    end
  end

  context 'As a product owner' do
    let!(:owner) { create(:owner) }

    before do
      login_as owner
    end

    specify 'I can view all qualifications' do
      visit '/qualifications'
      expect(page).to have_content qualification1.title
      expect(page).to have_content qualification2.title
    end

    specify 'I can search qualifications by title' do
      visit '/qualifications'
      fill_in 'search[title]', with: qualification1.title
      click_on 'Search'

      expect(page).to have_content qualification1.title
      expect(page).to_not have_content qualification2.title
    end

    specify 'I can search qualifications by prefix' do
      visit '/qualifications'
      fill_in 'search[prefix]', with: qualification1.prefix
      click_on 'Search'

      expect(page).to have_content qualification1.title
      expect(page).to_not have_content qualification2.title
    end

    specify 'I can create a new qualification' do
      visit '/qualifications/new'

      fill_in 'Title', with: 'PhD Computer Science'
      fill_in 'Prefix', with: 'PhD'
      fill_in 'Description', with: 'Doctorate in Computer Science'
      select 'Level 8', from: 'Education level'
      select 'Pass/Fail', from: 'Grade format'

      click_on 'Create Qualification'

      expect(page).to have_content 'Qualification was successfully created.'
      expect(page).to have_content 'PhD Computer Science'
    end

    specify 'I can edit a qualification' do
      visit "/qualifications/#{qualification1.id}/edit"

      fill_in 'Title', with: 'Updated BSc Computer Science'
      fill_in 'Description', with: 'Updated description'
      click_on 'Update Qualification'

      expect(page).to have_content 'Qualification was successfully updated.'
      expect(page).to have_content 'Updated BSc Computer Science'
    end

    specify 'I can delete a qualification' do
      visit '/qualifications'

      within("tr", text: qualification1.title) do
        click_on 'Destroy'
      end

      expect(page).to have_content 'Qualification was successfully destroyed.'
      expect(page).to_not have_content qualification1.title
    end

    specify 'I see validation errors when creating an invalid qualification' do
      visit '/qualifications/new'
      click_on 'Create Qualification'

      expect(page).to have_content "Title can't be blank"
      expect(page).to have_content "Prefix can't be blank"
    end
  end
end 