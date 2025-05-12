# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the job page' do
  let!(:career_type)  { FactoryBot.create(:career_type) }
  let!(:career)       { FactoryBot.create(:career, career_type: career_type) }
  let!(:industry)     { FactoryBot.create(:industry, name: 'Tech') }
  let!(:sfia_skill)   { FactoryBot.create(:sfia_skill, title: 'Programming') }

  let!(:mast_qualifications) { create(:masters_degree) }
  let!(:bach_qualifications) { create(:bachelors_honours_degree) }
  let!(:a_level_qualifications) { create(:a_level) }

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

    specify 'I can search by job title' do
      visit '/jobs'
      fill_in 'Title', with: mid_level_job.title
      click_on 'Search'

      expect(page).to have_content mid_level_job.title
      expect(page).to_not have_content senior_job.title
      expect(page).to_not have_content research_job.title
    end

    specify 'I can search by partial job title' do
      visit '/jobs'
      fill_in 'Title', with: mid_level_job.title[0..2]
      click_on 'Search'

      expect(page).to have_content mid_level_job.title
      expect(page).to_not have_content senior_job.title
      expect(page).to_not have_content research_job.title
    end

    specify 'I can filter by industry' do
      visit '/jobs'
      select 'Tech', from: 'search[industry_id]'
      click_on 'Search'

      expect(page).to have_content mid_level_job.title
      expect(page).to have_content senior_job.title
      expect(page).to_not have_content research_job.title
    end

    specify 'I can filter by Research industry' do
      visit '/jobs'
      select 'Research', from: 'search[industry_id]'
      click_on 'Search'

      expect(page).to have_content research_job.title
      expect(page).to_not have_content mid_level_job.title
      expect(page).to_not have_content senior_job.title
    end

    specify 'I can see a specific job' do
      visit '/jobs'
      within "#job_#{mid_level_job.id}" do
        click_on 'Show'
      end

      expect(page).to have_content mid_level_job.title
      expect(page).to have_content mid_level_job.description
      expect(page).to have_content mid_level_job.industry.name
      expect(page).to have_content mid_level_job.career_type.title
      expect(page).to have_content 'Back'

      expect(page).to_not have_content senior_job.title
      expect(page).to_not have_content research_job.title
    end

    specify 'Job view count increases when a normal user views a job' do
      initial_views = mid_level_job.views_count || 0

      visit '/jobs'
      within "#job_#{mid_level_job.id}" do
        click_on 'Show'
      end

      mid_level_job.reload

      expect(mid_level_job.views_count).to eq(initial_views + 1)

      expect(page).not_to have_content('Views:')
    end

    specify 'I can sort by job title in ascending order' do
      visit '/jobs?q[s]=title+asc'

      job_titles = page.all('td a').map(&:text)

      expect(job_titles).to include('Mid Engineer')
      expect(job_titles).to include('Senior Engineer')
      expect(job_titles).to include('Researcher')

      # Assert that the job titles are in the correct ascending order
      expect(job_titles.index('Mid Engineer')).to be < job_titles.index('Researcher')
      expect(job_titles.index('Researcher')).to be < job_titles.index('Senior Engineer')
    end

    specify 'I can sort by job title in descending order' do
      visit '/jobs?q[s]=title+desc'

      job_titles = page.all('td a').map(&:text)

      expect(job_titles).to include('Mid Engineer')
      expect(job_titles).to include('Senior Engineer')
      expect(job_titles).to include('Researcher')

      # Assert that the job titles are in the correct descending order
      expect(job_titles.index('Senior Engineer')).to be < job_titles.index('Researcher')
      expect(job_titles.index('Researcher')).to be < job_titles.index('Mid Engineer')
    end

    specify 'I can view the jobs listing' do
      visit '/jobs'
      expect(page).to have_content 'Job Listings'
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

  context 'As a product owner' do
    let!(:product_owner) { create(:owner) }

    let!(:mid_level_job) do
      FactoryBot.create(:job, title: 'Mid Engineer', industry: industry, career: career, career_type: career_type,
                              views_count: 10)
    end

    let!(:senior_job) do
      FactoryBot.create(:job, title: 'Senior Engineer', industry: industry, career: career, career_type: career_type)
    end

    before { login_as product_owner }

    describe 'Creating and managing jobs' do
      specify 'I can create a new job' do
        visit '/jobs/new'
        expect(page).to have_content 'New Job'
      end

      specify 'I can create a job with nested SFIA skills', js: true do
        visit '/jobs/new'

        fill_in 'Title', with: 'Machine Learning Engineer'
        fill_in 'Description', with: 'Develops AI models.'
        select career.name, from: 'Career'
        select industry.name, from: 'Industry'

        select 'Programming', from: 'Skill'
        select 'Level 5', from: 'Level'

        click_on 'Create Job'

        expect(page).to have_content 'Job was successfully created.'
        expect(page).to have_content 'Machine Learning Engineer'
      end

      specify 'I see validation errors for missing fields' do
        visit '/jobs/new'
        click_on 'Create Job'

        expect(page).to have_content "Title can't be blank"
        expect(page).to have_content "Description can't be blank"
      end

      let!(:job) do
        create(:job, title: 'Backend Engineer', industry: industry, career: career, career_type: career_type)
      end

      specify 'I can edit an existing job', js: true do
        visit "/jobs/#{job.id}/edit"

        fill_in 'Title', with: 'Updated Backend Engineer'
        click_on 'Update Job'

        expect(page).to have_content 'Job was successfully updated.'
        expect(page).to have_content 'Updated Backend Engineer'
      end

      specify 'I can edit an existing job skills', js: true do
        visit "/jobs/#{job.id}/edit"

        click_on 'Remove'

        click_on 'Update Job'

        expect(page).to have_content 'Job was successfully updated.'
        expect(page).to_not have_content sfia_skill.title.to_s
      end

      specify 'I can edit a Job Qualifications', js: true do
        visit '/'

        click_on 'Jobs'

        within "#job_#{mid_level_job.id}" do
          click_on 'Edit'
        end

        within all('.nested-qualification').first do
          find('select[name*="qualification_id"]').select 'Master\'s Degree in Computer Science'
          find('select[name*="grade"]').select '2:1'
        end

        click_on 'Update Job'

        expect(page).to have_content 'Master\'s Degree in Computer Science (Min Grade 2:1)'

        visit '/'

        click_on 'Jobs'

        within "#job_#{mid_level_job.id}" do
          click_on 'Edit'
        end

        within '.nested-qualification' do
          click_on 'Remove'
        end

        click_on 'Update Job'

        expect(page).to have_content 'Job was successfully updated.'
        expect(page).to_not have_content 'Master\'s Degree in Computer Science (Min Grade 2:1)'
      end

      specify 'I can destroy a job' do
        visit '/jobs'
        within "#job_#{job.id}" do
          click_on 'Delete'
        end
        expect(page).to_not have_content job.title
      end
    end

    specify 'I can see the view count but their own views do not increment it' do
      job = FactoryBot.create(:job, title: 'Owner Job', industry: industry, career: career, career_type: career_type)

      visit "/jobs/#{job.id}"

      original_views = job.views_count || 0

      job.reload

      expect(job.views_count).to eq(original_views)

      expect(page).to have_content('Views:')
      expect(page).to have_content(original_views.to_s)
    end

    specify 'I can sort by job title in ascending order' do
      visit '/jobs?q[s]=title+asc'

      job_titles = page.all('td a').map(&:text)

      expect(job_titles).to include('Mid Engineer')
      expect(job_titles).to include('Senior Engineer')

      expect(job_titles.index('Mid Engineer')).to be < job_titles.index('Senior Engineer')
    end

    specify 'I can sort by job title in descending order' do
      visit '/jobs?q[s]=title+desc'

      job_titles = page.all('td a').map(&:text)

      expect(job_titles).to include('Mid Engineer')
      expect(job_titles).to include('Senior Engineer')

      expect(job_titles.index('Senior Engineer')).to be < job_titles.index('Mid Engineer')
    end

    specify 'I can sort by views count in ascending order' do
      visit '/jobs?q[s]=views_count+asc'

      job_titles = page.all('td a').map(&:text)

      expect(job_titles).to include('Mid Engineer')
      expect(job_titles).to include('Senior Engineer')

      expect(job_titles.index('Senior Engineer')).to be < job_titles.index('Mid Engineer')
    end

    specify 'I can sort by views count in descending order' do
      visit '/jobs?q[s]=views_count+desc'

      job_titles = page.all('td a').map(&:text)

      expect(job_titles).to include('Mid Engineer')
      expect(job_titles).to include('Senior Engineer')

      expect(job_titles.index('Mid Engineer')).to be < job_titles.index('Senior Engineer')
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
