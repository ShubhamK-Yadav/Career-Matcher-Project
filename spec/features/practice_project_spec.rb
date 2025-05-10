# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Using the Practice Project page' do
  context 'as any user' do
    let!(:practice_project) { FactoryBot.create(:practice_project) }
    let!(:sfia_skill) { FactoryBot.create(:sfia_skill) }
    let!(:practice_project_sfia_skill) do
      FactoryBot.create(:practice_project_sfia_skill)
    end

    after do
      PracticeProjectSfiaSkill.delete_all
      PracticeProject.delete_all
      SfiaSkill.delete_all
    end

    specify 'I can access the Practice Project page' do
      visit practice_projects_path
      expect(page).to have_content 'test name'
    end
    specify 'I can access individual Projects' do
      visit practice_projects_path
      click_on 'test name'

      expect(page).to have_content 'test name'
      expect(page).to have_content 'test description'
    end
  end
  context 'When logged in as a product owner' do
    let!(:owner) { FactoryBot.create(:owner) }
    let!(:practice_project) { FactoryBot.create(:practice_project) }

    before do
      login_as owner
    end
    after do
      PracticeProject.delete_all
    end

    specify 'I can delete Practice Projects' do
      visit practice_projects_path
      click_on 'test name'

      expect(page).to have_content 'Destroy'
      click_on 'Destroy'

      visit practice_projects_path
      expect(page).to_not have_content 'test name'
    end

    specify 'I can edit individual practice project' do
      visit practice_projects_path
      click_on 'test name'

      expect(page).to have_content 'Edit'
      click_on 'Edit'

      expect(page).to have_content 'Save'
      expect(page).to have_content 'Name'
      expect(page).to have_content 'Description'
      expect(page).to have_content 'Sfia skills'

      fill_in 'Name', with: 'test name 2'
      click_on 'Save'

      visit practice_projects_path
      expect(page).to have_content 'test name 2'
    end
  end
end
