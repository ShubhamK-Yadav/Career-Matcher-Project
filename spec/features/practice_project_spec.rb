# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Using the Practice Project page' do # rubocop:disable Metrics/BlockLength
  context 'When not logged in as a user' do
    specify 'I cannot access the Practice Project page' do
      visit practice_projects_path
      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end
    specify 'I cannot access the Practice Project page' do
      visit '/'
      click_on 'Training'
      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end
  end
  context 'When logged in as a user' do
    let!(:normal_user) { FactoryBot.create(:normal_user) }
    let!(:practice_project) { FactoryBot.create(:practice_project) }
    let!(:sfia_skill) { FactoryBot.create(:sfia_skill) }
    let!(:practice_project_sfia_skill) do
      FactoryBot.create(:practice_project_sfia_skill)
    end

    before do
      login_as normal_user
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
end
