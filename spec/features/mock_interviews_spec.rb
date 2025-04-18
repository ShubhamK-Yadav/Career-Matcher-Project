# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the career page' do # rubocop:disable Metrics/BlockLength
  context 'As a non logged in user' do
    specify 'I cannot access the Mock Interviews page' do
      visit '/'
      within '.navbar', text: 'Mock Interviews' do
        click_on 'Mock Interviews'
      end

      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end
  end

  context 'As a normal user' do # rubocop:disable Metrics/BlockLength
    let!(:normal_user) { FactoryBot.create(:normal_user) }
    let!(:other_normal_user) { FactoryBot.create(:normal_user, email: 'other_user@sheffield.ac.uk') }
    let!(:interview_question) { FactoryBot.create(:interview_question) }

    before do
      login_as normal_user
    end

    specify 'I can access the mock interview page' do
      visit '/'
      within '.navbar', text: 'Mock Interviews' do
        click_on 'Mock Interviews'
      end

      expect(page).to have_content 'My Mock Interviews'
    end

    specify 'I can create a new mock interview' do
      visit '/'
      within '.navbar', text: 'Mock Interviews' do
        click_on 'Mock Interviews'
      end

      click_on 'Create New Mock Interview'

      expect(page).to have_content 'Mock interview created.'
      expect(page).to have_content interview_question.content
    end

    specify 'I can create a new mock interview and reply to it' do
      visit '/'
      within '.navbar', text: 'Mock Interviews' do
        click_on 'Mock Interviews'
      end

      click_on 'Create New Mock Interview'

      fill_in 'mock_reply[content]', with: 'A reply to the question.'

      click_on 'Reply'

      expect(page).to have_content 'Reply added.'
      expect(page).to have_content 'A reply to the question.'
    end

    specify 'I can create a new mock interview and reply to it and see the reply counter has increased' do
      visit '/'
      within '.navbar', text: 'Mock Interviews' do
        click_on 'Mock Interviews'
      end

      click_on 'Create New Mock Interview'

      fill_in 'mock_reply[content]', with: 'A reply to the question.'

      click_on 'Reply'

      click_on 'Back to My Interviews'

      expect(page).to have_content 'Replies: 1'
    end

    specify 'I can create a new mock interview and no one else can see it' do
      visit '/'
      within '.navbar', text: 'Mock Interviews' do
        click_on 'Mock Interviews'
      end

      click_on 'Create New Mock Interview'

      click_on 'Back to My Interviews'

      expect(page).to have_content interview_question.content

      login_as other_normal_user

      within '.navbar', text: 'Mock Interviews' do
        click_on 'Mock Interviews'
      end

      expect(page).to_not have_content interview_question.content
    end

    specify 'I can create a new mock interview and no one else can directly visit it' do
      visit '/'
      within '.navbar', text: 'Mock Interviews' do
        click_on 'Mock Interviews'
      end

      click_on 'Create New Mock Interview'

      click_on 'Back to My Interviews'

      expect(page).to have_content interview_question.content

      login_as other_normal_user

      within '.navbar', text: 'Mock Interviews' do
        click_on 'Mock Interviews'
      end

      visit mock_interview_path(normal_user.mock_interviews[0])

      expect(page).to have_content 'You are not authorized to access this page.'
    end
  end

  context 'As a product owner' do # rubocop:disable Metrics/BlockLength
    let!(:normal_user) { FactoryBot.create(:normal_user) }
    let!(:other_normal_user) { FactoryBot.create(:normal_user, email: 'other_user@sheffield.ac.uk') }
    let!(:mock_interview1) { FactoryBot.create(:mock_interview, question: 'A simple question', user: normal_user) }
    let!(:mock_interview2) do
      FactoryBot.create(:mock_interview, question: 'A complex question', user: other_normal_user)
    end
    let!(:owner_user) { FactoryBot.create(:owner) }
    let!(:interview_question) { FactoryBot.create(:interview_question) }

    before do
      login_as owner_user
    end

    specify 'I can access the mock interview page' do
      visit '/'
      within '.navbar', text: 'Mock Interviews' do
        click_on 'Mock Interviews'
      end

      expect(page).to have_content 'My Mock Interviews'
    end

    specify 'I can see both of the mock interview page' do
      visit '/'
      within '.navbar', text: 'Mock Interviews' do
        click_on 'Mock Interviews'
      end

      expect(page).to have_content mock_interview1.question
      expect(page).to have_content mock_interview2.question
    end

    specify 'I can reply to a mock interview' do
      visit '/'
      within '.navbar', text: 'Mock Interviews' do
        click_on 'Mock Interviews'
      end

      visit mock_interview_path(mock_interview1)

      fill_in 'mock_reply[content]', with: 'A reply to the question.'

      click_on 'Reply'

      expect(page).to have_content 'Reply added.'
      expect(page).to have_content 'A reply to the question.'
    end

    specify 'I can reply to a mock interview and normal user can see it' do
      visit '/'
      within '.navbar', text: 'Mock Interviews' do
        click_on 'Mock Interviews'
      end

      visit mock_interview_path(mock_interview1)

      fill_in 'mock_reply[content]', with: 'A reply to the question.'

      click_on 'Reply'

      login_as normal_user

      visit mock_interview_path(mock_interview1)

      expect(page).to have_content 'A reply to the question.'
    end

    specify 'A normal user can reply and I can see it' do
      visit '/'
      within '.navbar', text: 'Mock Interviews' do
        click_on 'Mock Interviews'
      end

      login_as normal_user

      visit mock_interview_path(mock_interview1)

      fill_in 'mock_reply[content]', with: 'A reply to the question.'

      click_on 'Reply'

      login_as owner_user

      visit mock_interview_path(mock_interview1)

      expect(page).to have_content 'A reply to the question.'
    end
  end

  context 'As normal user I cannot use security vulnerability' do # rubocop:disable Metrics/BlockLength
    let!(:normal_user) { FactoryBot.create(:normal_user) }
    let!(:mock_interview) { FactoryBot.create(:mock_interview, question: 'A simple question', user: normal_user) }
    let!(:interview_question) { FactoryBot.create(:interview_question) }

    before do
      login_as normal_user
    end

    specify 'I cannot do sql injection' do
      malicious_input = "test'; DROP TABLE users; --"

      visit mock_interview_path(mock_interview)
      fill_in 'mock_reply[content]', with: malicious_input
      click_on 'Reply'

      expect(User.count).to be > 0
    end

    specify 'I cannot do xss scripting' do
      visit mock_interview_path(mock_interview)
      expected_current_host = current_host

      malicious_input = "<h1>MyContent</h1>
                                <script>
                                  (function() {
                                    window.location.replace('http://api.rubyonrails.org/classes/ActionView/Helpers/SanitizeHelper.html');
                                  })();
                                </script>"

      fill_in 'mock_reply[content]', with: malicious_input
      click_on 'Reply'

      expect(current_host).to eq expected_current_host
    end
  end
end
