# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the industry page' do
  context 'As a non-logged-in user' do
    specify 'I cannot access the industry page' do
      visit_industry_page
      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end
  end

  context 'As a normal user' do
    let!(:normal_user) { FactoryBot.create(:normal_user) }
    let!(:industry) { FactoryBot.create(:industry, name: 'Software Engineering') }
    let!(:healthcare) { FactoryBot.create(:industry, name: 'Healthcare') }

    before { login_as normal_user }

    describe 'Industry restrictions for normal user' do
      specify 'I cannot see Edit or Destroy buttons' do
        visit "/industries/#{industry.id}"
        expect(page).to_not have_content 'Edit'
        expect(page).to_not have_content 'Destroy'
      end

      specify 'I cannot go to an edit link' do
        visit "/industries/#{industry.id}/edit"
        expect(page).to have_content 'You are not authorized to access this page.'
      end
    end
  end

  context 'As normal user I cannot use security vulnerability' do
    let!(:normal_user) { FactoryBot.create(:normal_user) }
    let!(:industry) { FactoryBot.create(:industry) }
    let!(:tech_industry) { FactoryBot.create(:industry, name: 'Tech') }

    before { login_as normal_user }

    describe 'Security Tests for SQL Injection and XSS' do
      specify 'I cannot do SQL injection in Industry search' do
        search_industry_by_name("#{industry.name}') OR '1'--")
        expect(page).to_not have_content industry.name
        expect(page).to_not have_content tech_industry.name
      end

      specify 'I cannot do XSS scripting in Industry search' do
        test_xss_in_search("<script>alert('XSS')</script>")
      end
    end
  end
end

