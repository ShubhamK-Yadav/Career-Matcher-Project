# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the industry page' do
  context 'As a normal user' do
    let!(:normal_user) { FactoryBot.create(:normal_user) }
    let!(:industry) { FactoryBot.create(:industry, name: 'Software Engineering') }
    let!(:healthcare) { FactoryBot.create(:industry, name: 'Healthcare') }

    before { login_as normal_user }

    describe 'Industry access and search functionality' do
      specify 'I can access the industry page' do
        visit_industry_page
        expect(page).to have_content 'Listing Industries'
      end

      specify 'I can view all industries' do
        visit_industry_page
        expect(page).to have_content industry.name
        expect(page).to have_content healthcare.name
      end

      specify 'I can search by industry name' do
        search_industry_by_name(industry.name)
        expect(page).to have_content industry.name
        expect(page).to_not have_content healthcare.name
      end

      specify 'I can search by partial industry name' do
        search_industry_by_name(industry.name[0..2])
        expect(page).to have_content industry.name
        expect(page).to_not have_content healthcare.name
      end

      specify 'I can see a specific industry' do
        visit_industry_page
        within "#industry_#{industry.id}" do
          click_on 'Show'
        end
        expect(page).to have_content industry.name
        expect(page).to have_content 'Back'
        expect(page).to_not have_content healthcare.name
      end
    end
  end

  context 'As a product owner' do
    let!(:product_owner) { FactoryBot.create(:owner) }

    before { login_as product_owner }

    describe 'Product owner capabilities' do
      specify 'I can access the industry page' do
        visit_industry_page
        expect(page).to have_content 'Listing Industries'
      end

      specify 'I can view the create a new industry page' do
        visit '/industries/new'
        expect(page).to have_content 'New Industry'
      end

      specify 'I can create a new industry' do
        create_new_industry('Software Engineering')
        expect(page).to have_content 'Software Engineering'
      end

      specify 'I can create a new industry with sensible values' do
        visit '/industries/new'
        click_on 'Create Industry'
        expect(page).to have_content "Name can't be blank"

        create_new_industry('Software Engineering')
        expect(page).to have_content 'Industry was successfully created.'
        expect(page).to have_content 'Software Engineering'
      end

      let!(:industry) { FactoryBot.create(:industry) }

      specify 'I can edit an industry' do
        visit "/industries/#{industry.id}/edit"
        fill_in 'Name', with: 'Software Engineering - Updated'
        click_on 'Update Industry'
        expect(page).to have_content 'Industry was successfully updated.'
        expect(page).to have_content 'Software Engineering - Updated'
      end
    end
  end
end
