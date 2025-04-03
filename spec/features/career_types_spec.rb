require 'rails_helper'

RSpec.describe 'Interacting with the Career Types page' do
    let!(:product_owner) { FactoryBot.create(:owner) }

    before do
        login_as product_owner
    end

    specify 'I can access the Career Types page' do
        visit '/'
        within '.navbar', text: 'Career' do
            click_on 'Career'
        end

        click_on 'Career Types'

        expect(page).to have_content 'Career Types'
    end

    specify 'I can add a Career Adjacent' do
        visit '/'
        within '.navbar', text: 'Career' do
          click_on 'Career'
        end
  
        within "#career_#{career.id}" do
          click_on 'Edit'
        end
  
        select senior_career.name.to_s, from: 'career_adjacency_adjacent_id'
  
        click_on 'Add An Adjacent'
  
        expect(page).to have_content 'Career adjacent was successfully added.'
        expect(page).to have_link senior_career.name.to_s
    end
  

    specify 'I can remove a Career Adjacent' do
        visit '/'
        within '.navbar', text: 'Career' do
          click_on 'Career'
        end
  
        within "#career_#{career.id}" do
          click_on 'Edit'
        end
  
        select senior_career.name.to_s, from: 'career_adjacency_adjacent_id'
  
        click_on 'Add An Adjacent'
  
        expect(page).to have_link senior_career.name.to_s
  
        click_on 'Edit'
  
        click_on 'Remove'
  
        expect(page).to have_content 'Career adjacent was successfully destroyed.'
        expect(page).to_not have_link senior_career.name.to_s
    end
end
