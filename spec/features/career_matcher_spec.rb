# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Career Matching Feature', type: :feature do
  let!(:user) { create(:user) }

  # Base SFIA skills
  let!(:programming) { create(:programming_skill) }
  let!(:testing) { create(:testing_skill) }
  let!(:data_analysis) { create(:data_analysis_skill) }
  let!(:formal_research) { create(:formal_research_skill) }

  let!(:researcher) do
    create(:researcher, create_associations: false).tap do |career|
      create(:researcher_programming_skill, career:, sfia_skill: programming)
      create(:researcher_data_analysis_skill, career:, sfia_skill: data_analysis)
      create(:researcher_formal_research_skill, career:, sfia_skill: formal_research)
    end
  end

  let!(:mid_level) do
    create(:mid_level_career, create_associations: false).tap do |career|
      create(:mid_level_programming_skill, career:, sfia_skill: programming)
      create(:mid_level_testing_skill, career:, sfia_skill: testing)
    end
  end

  let(:give_user_skill) do
    lambda do |skill, level|
      user.user_sfia_skills.find_or_initialize_by(sfia_skill: skill).update!(sfia_level: level)
    end
  end

  before do
    login_as user
    user.user_sfia_skills.destroy_all
  end

  scenario 'shows only careers with 40%+ match' do
    give_user_skill.call(programming, 3)

    visit match_careers_path

    expect(page).to have_content 'Mid Level Software Engineer'
    expect(page).to_not have_content 'Computer Science Research Associate'
  end

  scenario 'displays matched and missing skills correctly for partial match' do
    give_user_skill.call(programming, 3)

    visit match_careers_path
    expect(page).to have_content 'Matched Skills:'
    expect(page).to have_content 'Programming/Software Development (L3)'
    expect(page).to have_content 'Missing Skills:'
    expect(page).to have_content 'Functional Testing (L3)'
    expect(page).to_not have_content 'Skills Below Required Level'
    expect(page).to_not have_content 'Formal Research'
  end

  scenario 'includes underleveled skills when not fully matched for complex career' do
    give_user_skill.call(programming, 3)
    give_user_skill.call(data_analysis, 4)
    give_user_skill.call(formal_research, 2) # underleveled

    visit match_careers_path
    expect(page).to have_content 'Computer Science Research Associate'
    expect(page).to have_content 'Matched Skills:'
    expect(page).to have_content 'Programming/Software Development (L3) Data Analytics (L4)'
    expect(page).to have_content 'Skills Below Required Level:'
    expect(page).to have_content 'Formal Research (L4)'
  end

  scenario 'shows full match for a user with all required skills' do
    give_user_skill.call(programming, 3)
    give_user_skill.call(testing, 3)
    visit match_careers_path
    expect(page).to have_content 'Mid Level Software Engineer'
    expect(page).to have_content '100% Match'
    expect(page).to have_content 'Matched Skills:'
    expect(page).to have_content 'Programming/Software Development (L3) Functional Testing (L3)'
    expect(page).to_not have_content 'Skills Below Required Level'
    expect(page).to_not have_content 'Missing Skills'
  end

  scenario 'displays message when no skills have been added' do
    visit match_careers_path

    expect(page).to have_content 'You haven\'t added any SFIA skills yet. Add your skills in your profile to '
    expect(page).to have_content 'see relevant career matches.'
  end

  scenario 'displays message when no careers match' do
    give_user_skill.call(programming, 1)
    visit match_careers_path

    expect(page).to have_content 'No partial matches found with your current skills.'
  end
end
