# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the FAQ page as a user -' do # rubocop:disable Metrics/BlockLength
  let!(:question) { FactoryBot.create(:question, content: 'Factory Content') }
  let!(:answer) { FactoryBot.create(:answer) }
  let!(:owner) { FactoryBot.create(:owner, role: 2) }

  after(:all) do
    User.delete_all
    Answer.delete_all
    Question.delete_all
  end

  context 'Submitting an FAQ question as a visitor' do # rubocop:disable Metrics/BlockLength
    specify 'I can access the FAQ page from the home page' do
      visit '/'
      within '.navbar', text: 'FAQ' do
        click_on 'FAQ'
      end

      expect(page).to have_content 'Add a Question'
    end

    specify 'After visiting the FAQ page, I can submit an FAQ question' do
      visit '/'
      within '.navbar', text: 'FAQ' do
        click_on 'FAQ'
      end

      expect(page).to have_content 'Add a Question'

      click_on 'Add a Question'

      fill_in 'Your Question', with: 'MyContent'
      fill_in 'Your Email', with: 'MyEmail@gmail.com'
      click_on 'Submit Question'

      expect(page).to have_content 'Your question has been submitted!'
    end

    specify 'I cannot access the edit answer page' do
      visit '/'
      within '.navbar', text: 'FAQ' do
        click_on 'FAQ'
      end

      click_on 'Add a Question'

      fill_in 'Your Question', with: 'MyContent'
      fill_in 'Your Email', with: 'MyEmail@gmail.com'
      click_on 'Submit Question'

      visit questions_path
      within(:css, 'li') do
        expect(page).to_not have_button 'Submit Answer'
        expect(page).to_not have_button 'Edit Answer'
        expect(page).to_not have_button 'Archive'
        expect(page).to_not have_button 'Unarchive'
      end

      visit edit_question_answer_path(question.id, answer.id)

      expect(page).to_not have_content 'Edit your answer'
    end
  end

  context 'Interact with the FAQ page as the product owner:' do # rubocop:disable Metrics/BlockLength
    before { login_as owner }
    specify 'I can submit a question' do
      visit '/'
      within '.navbar', text: 'FAQ' do
        click_on 'FAQ'
      end

      click_on 'Add a Question'

      fill_in 'Your Question', with: 'Test Question'
      fill_in 'Your Email', with: 'MyEmail@gmail.com'
      click_on 'Submit Question'

      expect(page).to have_content 'Your question has been submitted!'

      within '.navbar', text: 'FAQ' do
        click_on 'FAQ'
      end

      expect(page).to have_content 'Test Question'
    end

    specify 'I can submit responses to questions' do
      visit '/'
      within '.navbar', text: 'FAQ' do
        click_on 'FAQ'
      end

      click_on 'Add a Question'
      fill_in 'Your Question', with: 'Test Question'
      fill_in 'Your Email', with: 'Test Email'
      click_on 'Submit Question'

      within(:css, 'li') do
        fill_in 'Write your answer here...', with: 'TestAnswer'
        click_on 'Submit Answer'
      end

      expect(page).to have_content 'Answer added successfully'
    end

    specify 'I can submit responses to questions and if it fails it tells me' do
      allow_any_instance_of(Answer).to receive(:valid?).and_return(false)

      visit '/'
      within '.navbar', text: 'FAQ' do
        click_on 'FAQ'
      end

      click_on 'Add a Question'
      fill_in 'Your Question', with: 'Test Question'
      fill_in 'Your Email', with: 'Test Email'
      click_on 'Submit Question'

      within(:css, 'li') do
        fill_in 'Write your answer here...', with: 'TestAnswer'
        click_on 'Submit Answer'
      end

      expect(page).to have_content 'Failed to submit your answer. Please try again.'
    end

    specify 'I can edit my answer as a product owner' do
      visit '/'
      within '.navbar', text: 'FAQ' do
        click_on 'FAQ'
      end

      visit edit_question_answer_path(question.id, answer.id)

      within(:css, 'form') do
        expect(page).to have_content('Edit your answer')
      end

      fill_in 'answer_content', with: 'Updated Answer'
      click_on 'Update Answer'

      expect(page).to have_content('Updated Answer')
    end

    specify 'I can edit my answer as a product owner and if it fails it tells me' do
      allow_any_instance_of(Answer).to receive(:valid?).and_return(false)

      visit '/'
      within '.navbar', text: 'FAQ' do
        click_on 'FAQ'
      end

      visit edit_question_answer_path(question.id, answer.id)

      within(:css, 'form') do
        expect(page).to have_content('Edit your answer')
      end

      fill_in 'answer_content', with: 'Updated Answer'
      click_on 'Update Answer'

      expect(page).to have_content('Failed to update your answer. Please try again.')
    end

    specify 'I can archive a question' do
      visit questions_path

      expect(page).to have_content(question.content)

      within(:css, "#question_#{question.id}") do
        click_on 'Archive'
      end

      expect(page).to have_content 'Unarchive'

      logout

      visit questions_path

      expect(page).to_not have_content question.content
    end

    specify 'I can unarchive a question' do
      visit questions_path

      within(:css, "#question_#{question.id}") do
        click_on 'Archive'
      end

      logout

      visit questions_path

      expect(page).to_not have_content(question.content)

      login_as owner

      visit questions_path

      within(:css, "#question_#{question.id}") do
        click_on 'Unarchive'
      end

      expect(page).to have_content 'Archive'

      logout

      visit questions_path

      within(:css, "#question_#{question.id}") do
        expect(page).to have_content question.content
      end
    end
  end
end

RSpec.context 'FAQ page security tests' do # rubocop:disable Metrics/BlockLength
  specify 'After visiting the FAQ page, the FAQ can not be attacked by XSS' do
    visit '/'
    within '.navbar', text: 'FAQ' do
      click_on 'FAQ'
    end

    expected_current_host = current_host

    expect(page).to have_content 'Add a Question'

    click_on 'Add a Question'

    fill_in 'Your Question', with: "<h1>MyContent</h1>
                                <script>
                                  (function() {
                                    window.location.replace('http://api.rubyonrails.org/classes/ActionView/Helpers/SanitizeHelper.html');
                                  })();
                                </script>"

    fill_in 'Your Email', with: 'MyEmail@gmail.com'
    click_on 'Submit Question'
    expect(current_host).to eq expected_current_host
    expect(page).to have_content 'Your question has been submitted!'
    expect(page).to have_content 'MyContent'
  end
  specify 'After visiting the FAQ page, the response can not be attacked by XSS' do
    visit '/'
    within '.navbar', text: 'FAQ' do
      click_on 'FAQ'
    end

    expected_current_host = current_host

    login_as FactoryBot.create(:user, role: 2)

    click_on 'Add a Question'
    fill_in 'Your Question', with: 'Test Content'
    fill_in 'Your Email', with: 'Test Email'
    click_on 'Submit Question'

    within(:css, 'li') do
      fill_in 'Write your answer here...', with: "<h1>TestAnswer</h1>
                                <script>
                                  (function() {
                                    window.location.replace('http://api.rubyonrails.org/classes/ActionView/Helpers/SanitizeHelper.html');
                                  })();
                                </script>"
      click_on 'Submit Answer'
    end
    expect(page).to have_content 'Answer added successfully'
    expect(current_host).to eq expected_current_host
    expect(page).to have_content 'TestAnswer'
  end
end
