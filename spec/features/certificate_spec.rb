# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Using the Certificates page' do # rubocop:disable Metrics/BlockLength
  context 'When not logged in as a user' do
    specify 'I cannot access the Certificates page' do
      visit certificates_path
      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end
  end
  context 'When logged in as a user' do
    let!(:normal_user) { FactoryBot.create(:normal_user) }
    let!(:certificate) { FactoryBot.create(:certificate) }

    before do
      login_as normal_user
    end
    after do
      Certificate.delete_all
    end

    specify 'I can access the Certificates page' do
      visit certificates_path
      expect(page).to have_content 'Find a certificate that you related to your field:'
      expect(page).to have_content 'test name'
      expect(page).to have_content 'test category'
      expect(page).to have_content 'test related_areas'
    end
    specify 'I can access individual certificates' do
      visit certificates_path
      click_on 'test name'

      expect(page).to have_content 'test name'
      expect(page).to have_content 'test description'
      expect(page).to have_content 'test external_link'
      expect(page).to have_content 'test guide'
    end
  end
end
