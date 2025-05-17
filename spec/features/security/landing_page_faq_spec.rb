# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Interacting with the FAQ page as a user -' do
  let!(:question) { FactoryBot.create(:question, content: 'Factory Content') }
  let!(:answer) { FactoryBot.create(:answer) }
  let!(:owner) { FactoryBot.create(:owner, role: 2) }

  after(:all) do
    User.delete_all
    Answer.delete_all
    Question.delete_all
  end

  context 'Submitting an FAQ question as a visitor' do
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
end

RSpec.context 'FAQ page security tests' do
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
    fill_in 'Your Email', with: 'MyEmail@gmail.com'
    click_on 'Submit Question'

    within(:css, '.card-body') do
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
