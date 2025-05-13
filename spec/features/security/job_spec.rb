# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the job page' do
  let!(:career_type)  { FactoryBot.create(:career_type) }
  let!(:career)       { FactoryBot.create(:career, career_type: career_type) }
  let!(:industry)     { FactoryBot.create(:industry, name: 'Tech') }
  let!(:sfia_skill)   { FactoryBot.create(:sfia_skill, title: 'Programming') }

  context 'As a non-logged-in user' do
    specify 'I cannot access the job page' do
      visit '/jobs'
      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end
  end

  context 'As a normal user' do
    let!(:user) { create(:normal_user) }

    before { login_as user }

    let!(:mid_level_job) do
      FactoryBot.create(:job, title: 'Mid Engineer', industry: industry, career: career, career_type: career_type,
                              views_count: 10)
    end

    let!(:senior_job) do
      FactoryBot.create(:job, title: 'Senior Engineer', industry: industry, career: career, career_type: career_type)
    end

    let!(:research_industry) { FactoryBot.create(:industry, name: 'Research') }

    let!(:research_job) do
      FactoryBot.create(:job, title: 'Researcher', industry: research_industry, career: career,
                              career_type: career_type)
    end

    specify 'I cannot see create, edit, or destroy actions' do
      visit '/jobs'
      expect(page).to_not have_content 'New Job'
      expect(page).to_not have_content 'Edit'
      expect(page).to_not have_content 'Destroy'
    end

    specify 'I cannot access job creation form' do
      visit '/jobs/new'
      expect(page).to have_content 'You are not authorized to access this page.'
    end
  end

  context 'Security tests as a normal user' do
    let!(:user) { create(:normal_user) }

    before { login_as user }

    specify 'I cannot perform SQL injection via job title search' do
      visit '/jobs?q[title_cont]=\') OR \'1\'=\'1'
      expect(page).not_to have_content 'Backend Engineer'
    end

    specify 'I cannot inject XSS via job search' do
      visit '/jobs?q[title_cont]=<script>alert("XSS")</script>'
      expect(page.html).not_to include('<script>')
    end
  end
end
