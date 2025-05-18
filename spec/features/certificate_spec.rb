# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Using the Certificates page' do
  context 'as any user' do
    let!(:normal_user) { FactoryBot.create(:normal_user) }
    let!(:certificate) { FactoryBot.create(:certificate) }

    before do
      login_as normal_user
    end

    specify 'I can access the Certificates page' do
      visit certificates_path
      expect(page).to have_content 'test name'
      expect(page).to have_content 'test category'
      expect(page).to have_content 'test related_areas'
    end
    specify 'I can access individual certificates' do
      visit certificates_path
      click_on 'test name'
      expect(page).to have_content 'test name'
      expect(page).to have_content 'test description'
      expect(page).to have_content 'View more information'
      expect(page).to have_content 'test guide'
    end
  end
  context 'When logged in as a product owner' do
    let!(:owner) { FactoryBot.create(:owner) }
    let!(:certificate) { FactoryBot.create(:certificate) }

    before do
      login_as owner
    end
    after do
      Certificate.delete_all
    end

    specify 'I can delete Certificates' do
      visit certificates_path
      expect(page).to have_content 'Delete'
      click_on 'Delete'

      visit certificates_path
      expect(page).to_not have_content 'test name'
    end

    specify 'I can edit individual certificates' do
      visit certificates_path
      click_on 'test name'

      expect(page).to have_content 'Edit'
      click_on 'Edit'

      expect(page).to have_content 'Update Certificate'
      expect(page).to have_content 'Name'
      expect(page).to have_content 'Description'
      expect(page).to have_content 'External link'
      expect(page).to have_content 'Guide'

      fill_in 'Name', with: 'test name 2'
      click_on 'Update Certificate'

      visit certificates_path
      expect(page).to have_content 'test name 2'
    end
  end
end
