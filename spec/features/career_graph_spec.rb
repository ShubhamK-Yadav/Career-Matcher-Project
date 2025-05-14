# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the career graph page' do
  let!(:normal_user) { FactoryBot.create(:normal_user) }

  let(:career_type) { create(:career_type, title: 'Software Development') }
  let(:career_type2) { create(:career_type, title: 'DevOps') }

  # Create a chain of careers in Software Development
  let(:junior_dev) { create(:career, career_type: career_type, name: 'Junior Developer', level: 1) }
  let(:mid_dev) { create(:career, career_type: career_type, name: 'Mid Developer', level: 2) }
  let(:senior_dev) { create(:career, career_type: career_type, name: 'Senior Developer', level: 3) }

  # Create a chain of careers in DevOps
  let(:junior_devops) { create(:career, career_type: career_type2, name: 'Junior DevOps', level: 1) }
  let(:mid_devops) { create(:career, career_type: career_type2, name: 'Mid DevOps', level: 2) }
  let(:senior_devops) { create(:career, career_type: career_type2, name: 'Senior DevOps', level: 3) }

  # Create some skills and qualifications
  let(:programming_skill) { create(:sfia_skill, title: 'Programming', acronym: 'PROG') }
  let(:devops_skill) { create(:sfia_skill, title: 'DevOps', acronym: 'DEVO') }
  let(:degree) { create(:qualification, title: 'Computer Science Degree') }

  before do
    # Set up career promotions
    create(:career_promotion, career: junior_dev, successor: mid_dev)
    create(:career_promotion, career: mid_dev, successor: senior_dev)
    create(:career_promotion, career: junior_devops, successor: mid_devops)
    create(:career_promotion, career: mid_devops, successor: senior_devops)

    # Set up adjacent career types
    create(:career_adjacency, career_type: career_type, adjacent: career_type2)

    # Add skills to careers
    create(:career_sfia_skill, career: junior_dev, sfia_skill: programming_skill, sfia_level: 3)
    create(:career_sfia_skill, career: mid_dev, sfia_skill: programming_skill, sfia_level: 4)
    create(:career_sfia_skill, career: senior_dev, sfia_skill: programming_skill, sfia_level: 5)
    create(:career_sfia_skill, career: junior_devops, sfia_skill: devops_skill, sfia_level: 3)
    create(:career_sfia_skill, career: mid_devops, sfia_skill: devops_skill, sfia_level: 4)
    create(:career_sfia_skill, career: senior_devops, sfia_skill: devops_skill, sfia_level: 5)

    # Add qualifications
    create(:career_qualification, career: junior_dev, qualification: degree)
    create(:career_qualification, career: junior_devops, qualification: degree)

    # Calculate hop distances
    CareerHopDistanceService.new.recalculate_all
  end

  context 'As a non logged in user' do
    specify 'I cannot access the career page' do
      visit '/'
      within '.navbar', text: 'Career' do
        click_on 'Career Graph'
      end

      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end
  end

  context 'As a normal user', js: true do
    before do
      login_as normal_user
      visit '/'
    end

    def navigate_to_career_graph
      within '.navbar' do
        click_on 'Career'
        click_on 'Career Graph'
      end
      sleep_for_js
    end

    def set_careers(current_career: nil, goal_career: nil)
      visit '/profile'
      click_on 'Edit Profile'

      select current_career.name, from: 'Current Career' if current_career
      select goal_career.name, from: 'Career Goal' if goal_career

      click_button 'Save Profile'
    end

    def set_skills # rubocop:disable Metrics/AbcSize,Metrics/MethodLength
      visit '/profile/edit_skills'

      # Wait for the form to be fully loaded
      expect(page).to have_selector('form', wait: 2)
      
      # Wait for the first skill form to be present and visible
      expect(page).to have_selector('.nested-skill', visible: true, wait: 2)
      
      # Set the first skill
      within first('.nested-skill', visible: true) do
        select programming_skill.title, from: 'Skill', wait: 2
        select 'Level 4', from: 'Level', wait: 2
      end

      # Add another skill
      click_on 'Add Another Skill'

      # Wait for the second skill form to be present and visible
      expect(page).to have_selector('.nested-skill', count: 2, visible: true, wait: 2)
      
      # Set the second skill
      within all('.nested-skill', visible: true).last do
        select devops_skill.title, from: 'Skill', wait: 2
        select 'Level 3', from: 'Level', wait: 2
      end

      # Update skills
      click_on 'Update Skills'
      
      # Wait for the success message
      expect(page).to have_content('Skills updated successfully!', wait: 2)
    end

    specify 'I can view the career graph and some links between nodes' do
      navigate_to_career_graph
      expect(page).to have_content 'Graph Navigation'
      expect(page).to have_css('#career-graph-svg')
      expect(page).to have_css('#career-node-10')
      expect(page).to have_css('#career-node-11')
      expect(page).to have_css('#career-link-10-11')
    end

    specify 'I can view node data' do
      navigate_to_career_graph

      find('#career-node-2').click
      sleep_for_js

      find('.career-content') do
        expect(page).to have_content mid_dev.name
        expect(page).to have_content 'Not Qualified'
        expect(page).to have_link 'View Full Career Details', href: "/careers/#{mid_dev.id}"
      end
    end

    specify 'I can tab node data' do
      navigate_to_career_graph

      find('#career-graph-svg').click.send_keys(:tab).send_keys(:tab).send_keys(:tab).send_keys(:enter)

      sleep_for_js

      find('.career-content') do
        expect(page).to have_content mid_devops.name
        expect(page).to have_content 'Not Qualified'
        expect(page).to have_link 'View Full Career Details', href: "/careers/#{mid_devops.id}"
      end
    end

    specify 'If I have not selected a career I should see a warning' do
      navigate_to_career_graph

      sleep_for_js

      expect(page).to have_content 'No Current Career Set'
    end

    specify 'I can see the correct colours after setting my career' do
      set_careers(current_career: junior_dev, goal_career: senior_dev)
      navigate_to_career_graph

      # Wait for the graph to be fully rendered
      expect(page).to have_selector('#career-graph-svg', visible: true, wait: 2)
      
      # Wanted to avoid using page evaluate stuff, but selenium had DOM issues when trying to wait for tests
      user_color = page.evaluate_script('document.querySelector(".main-circle.user").getAttribute("fill")')
      expect(user_color).to eq('#2ecc71')

      goal_color = page.evaluate_script('document.querySelector(".main-circle.goal").getAttribute("fill")')
      expect(goal_color).to eq('#f1c40f')
    end

    specify 'If I select a career that I do not have skills for, it is not qualified' do
      set_careers(current_career: junior_dev, goal_career: nil)
      navigate_to_career_graph

      find("#career-node-#{senior_dev.id}").click
      sleep_for_js

      find('.career-content') do
        expect(page).to have_content 'Not Qualified'
        expect(page).to have_content 'You need to acquire all the required skills for this role.'
        expect(page).to have_content 'Programming (Level 5)'
        expect(page).to have_link 'View Full Career Details', href: "/careers/#{senior_dev.id}"
      end
    end

    specify 'If I select a career that I do have skills for, it is qualified' do
      set_careers(current_career: junior_dev, goal_career: nil)
      set_skills
      navigate_to_career_graph

      find('#career-node-3').click
      sleep_for_js

      find('.career-content') do
        expect(page).to have_content 'Qualified'
        expect(page).to have_link 'View Full Career Details', href: "/careers/#{senior_dev.id}"
      end
    end

    specify 'I can see the correct colours after setting my career to a different type' do
      set_careers(current_career: junior_dev, goal_career: senior_dev)
      navigate_to_career_graph

      # Wait for the graph to be fully rendered
      expect(page).to have_selector('#career-graph-svg', visible: true, wait: 2)


      # Wanted to avoid using page evaluate stuff, but selenium had DOM issues when trying to wait for tests
      user_color = page.evaluate_script('document.querySelector(".main-circle.user").getAttribute("fill")')
      expect(user_color).to eq('#2ecc71')

      goal_color = page.evaluate_script('document.querySelector(".main-circle.goal").getAttribute("fill")')
      expect(goal_color).to eq('#f1c40f')
    end
  end
end
