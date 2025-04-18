# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the career page' do # rubocop:disable Metrics/BlockLength
  context 'As a non logged in user' do
    specify 'I cannot access the career page' do
      visit '/'
      within '.navbar' do
        click_on 'Introduction to Portfolio'
      end

      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end
  end

  context 'As a normal user' do
    let!(:normal_user) { FactoryBot.create(:normal_user) }

    before do
      login_as normal_user
    end

    specify 'I can access the Introduction to Portfolio page' do
      visit '/'
      within '.navbar' do
        click_on 'Introduction to Portfolio'
      end

      expect(page).to have_content 'Introduction to Portfolios'
    end

    specify 'I can access the Professional Portfolio page' do
      visit '/'
      within '.navbar' do
        click_on 'Professional Portfolio'
      end

      expect(page).to have_content 'Creating a Professional Portfolio'
    end

    specify 'I can access the Industry Specific page' do
      visit '/'
      within '.navbar' do
        click_on 'Industry Specific'
      end

      expect(page).to have_content 'Tailoring Your Portfolio for Your Industry'
    end
  end
end
