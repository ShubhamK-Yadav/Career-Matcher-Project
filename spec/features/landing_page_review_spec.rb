# frozen_string_literal: true

require 'rails_helper'

RSpec.feature 'Submitting a Review as a visitor' do # rubocop:disable Metrics/BlockLength
  specify 'I can access the review page' do
    visit '/'
    click_on 'Reviews'
    expect(page).to have_content 'Listing Reviews'
  end

  specify 'I can access the new review page' do
    visit '/'
    click_on 'Reviews'
    click_on 'New Review'
    expect(page).to have_content 'New Review'
    expect(page).to have_content 'Content'
    expect(page).to have_content 'Name'
    expect(page).to have_content 'Stars'
  end

  specify 'I can submit a new review' do
    visit '/'
    click_on 'Reviews'
    click_on 'New Review'

    fill_in 'Content', with: 'A cool product'
    fill_in 'Name', with: 'Team 01'
    select '5', from: 'Stars'
    click_on 'Save'

    expect(page).to have_content 'A review by Team 01'
    expect(page).to have_content 'A cool product'
    expect(page).to have_content '5 stars'
  end

  specify 'I can submit a new review that can not be attacked by XSS' do
    visit '/'
    click_on 'Reviews'
    click_on 'New Review'

    expected_current_host = current_host

    fill_in 'Content', with: "<h1>A cool product</h1>
    <script>
      (function() {
        window.location.replace('http://api.rubyonrails.org/classes/ActionView/Helpers/SanitizeHelper.html');
      })();
    </script>"
    fill_in 'Name', with: 'Team 01'
    select '5', from: 'Stars'
    click_on 'Save'

    expect(current_host).to eq expected_current_host
    expect(page).to have_content 'A review by Team 01'
    expect(page).to have_content 'A cool product'
    expect(page).to have_content '5 stars'
  end

  specify 'If submitting submitted review fails it tells me' do
    allow_any_instance_of(Review).to receive(:valid?).and_return(false)

    visit '/'
    click_on 'Reviews'
    click_on 'New Review'

    fill_in 'Content', with: 'A cool product'
    fill_in 'Name', with: 'Team 01'
    select '5', from: 'Stars'
    click_on 'Save'

    expect(page).to have_content 'New Review'
  end

  context 'If there is an already submitted review' do # rubocop:disable Metrics/BlockLength
    let!(:review) { FactoryBot.create(:review) }
    let!(:review_archived) do
      FactoryBot.create(:review,
                        name: 'Bad guys', content: 'A terrible review that got archived',
                        archived: true)
    end

    specify 'I can see the already submitted review' do
      visit '/'
      click_on 'Reviews'

      expect(page).to have_content "A review by #{review.name}"
      expect(page).to have_content review.content
      expect(page).to have_content "#{review.stars} stars"
    end

    specify 'I can like the already submitted review' do
      visit '/'
      click_on 'Reviews'

      click_link(href: review_like_path(review))

      expect(page).to have_content '1'
    end

    specify 'I can dislike the already submitted review' do
      visit '/'
      click_on 'Reviews'

      click_link(href: review_dislike_path(review))

      expect(page).to have_content '1'
    end

    specify 'I can cannot see an archived review' do
      visit '/'
      click_on 'Reviews'

      expect(page).to_not have_content "A review by #{review_archived.name}"
      expect(page).to_not have_content review_archived.content
    end

    specify 'I can not archive submitted review' do
      visit '/'
      click_on 'Reviews'

      expect(page).not_to have_link('', href: review_archive_path(review))
    end

    specify 'If I try to archive a page it will ask me to sign in' do
      visit '/'
      click_on 'Reviews'

      visit review_archive_path(review).to_s

      expect(page).to have_content 'You need to sign in or sign up before continuing.'
    end

    specify 'I can not see the sort drop downs' do
      visit '/'
      click_on 'Reviews'

      expect(page).not_to have_select('sort_type', with_options: %w[Stars Likes Dislikes])
      expect(page).not_to have_select('sort_order', with_options: %w[Desc Asc])
    end

    specify 'I can not see the sort and reset buttons' do
      visit '/'
      click_on 'Reviews'

      expect(page).not_to have_button('Sort')
      expect(page).not_to have_link('Reset')
    end
  end
end

RSpec.feature 'Looking at a review as a Reporter' do # rubocop:disable Metrics/BlockLength
  let!(:reporter_user) { FactoryBot.create(:user, role: 1) }

  before { login_as reporter_user }

  specify 'I can access the review page' do
    visit '/'
    click_on 'Reviews'
    expect(page).to have_content 'Listing Reviews'
  end

  context 'If there is an already submitted review' do # rubocop:disable Metrics/BlockLength
    let!(:review) { FactoryBot.create(:review) }

    specify 'I can see the already submitted review' do
      visit '/'
      click_on 'Reviews'

      expect(page).to have_content "A review by #{review.name}"
      expect(page).to have_content review.content
      expect(page).to have_content "#{review.stars} stars"
    end

    specify 'I can like the already submitted review' do
      visit '/'
      click_on 'Reviews'

      click_link(href: review_like_path(review))

      expect(page).to have_content '1'
    end

    specify 'I can dislike the already submitted review' do
      visit '/'
      click_on 'Reviews'

      click_link(href: review_dislike_path(review))

      expect(page).to have_content '1'
    end

    specify 'I can not archive submitted review' do
      visit '/'
      click_on 'Reviews'

      expect(page).not_to have_link('', href: review_archive_path(review))
    end

    specify 'If I try to archive a page it will ask me to sign in' do
      visit '/'
      click_on 'Reviews'

      visit review_archive_path(review)

      expect(page).to have_content 'You are not authorized to access this page.'
    end

    specify 'I can not see the sort drop downs' do
      visit '/'
      click_on 'Reviews'

      expect(page).not_to have_select('sort_type', with_options: %w[Stars Likes Dislikes])
      expect(page).not_to have_select('sort_order', with_options: %w[Desc Asc])
    end

    specify 'I can not see the sort and reset buttons' do
      visit '/'
      click_on 'Reviews'

      expect(page).not_to have_button('Sort')
      expect(page).not_to have_link('Reset')
    end
  end
end

RSpec.feature 'Looking at a review as a Owner' do # rubocop:disable Metrics/BlockLength
  let!(:owner_user) { FactoryBot.create(:user, role: 2) }

  before { login_as owner_user }

  specify 'I can access the review page' do
    visit '/'
    click_on 'Reviews'
    expect(page).to have_content 'Listing Reviews'
  end

  context 'If there is an already submitted review' do # rubocop:disable Metrics/BlockLength
    let!(:review1) { FactoryBot.create(:review, stars: 5, likes: 1, dislikes: 3, content: 'R1') }
    let!(:review2) { FactoryBot.create(:review, stars: 3, likes: 5, dislikes: 1, content: 'R2') }
    let!(:review3) { FactoryBot.create(:review, stars: 1, likes: 3, dislikes: 5, content: 'R3') }

    specify 'I can see the already submitted review' do
      visit '/'
      click_on 'Reviews'

      expect(page).to have_content "A review by #{review1.name}"
      expect(page).to have_content review1.content
      expect(page).to have_content "#{review1.stars} stars"
    end

    specify 'I can like the already submitted review' do
      visit '/'
      click_on 'Reviews'

      click_link(href: review_like_path(review1))

      expect(page).to have_content '1'
    end

    specify 'I can dislike the already submitted review' do
      visit '/'
      click_on 'Reviews'

      click_link(href: review_dislike_path(review1))

      expect(page).to have_content '1'
    end

    specify 'I can see the archive button' do
      visit '/'
      click_on 'Reviews'

      expect(page).to have_content 'Archive status = false'
      expect(page).to have_link('', href: review_archive_path(review1))
    end

    specify 'I can archive submitted review' do
      visit '/'
      click_on 'Reviews'

      click_link(href: review_archive_path(review1))

      expect(page).to have_content 'Archive status = true'
    end

    specify 'I can unarchive submitted review' do
      visit '/'
      click_on 'Reviews'

      click_link(href: review_archive_path(review1))
      click_link(href: review_archive_path(review1))

      expect(page).to have_content 'Archive status = false'
    end

    specify 'If liking a submitted review fails it tells me' do
      allow_any_instance_of(Review).to receive(:valid?).and_return(false)

      visit '/'
      click_on 'Reviews'

      click_link(href: review_like_path(review1))

      expect(page).to have_content 'Error occurred. Try later.'
    end

    specify 'If disliking a submitted review fails it tells me' do
      allow_any_instance_of(Review).to receive(:valid?).and_return(false)

      visit '/'
      click_on 'Reviews'

      click_link(href: review_dislike_path(review1))

      expect(page).to have_content 'Error occurred. Try later.'
    end

    specify 'If archiving a submitted review fails it tells me' do
      allow_any_instance_of(Review).to receive(:valid?).and_return(false)

      visit '/'
      click_on 'Reviews'

      click_link(href: review_archive_path(review1))

      expect(page).to have_content 'Error occurred. Try later.'
    end

    specify 'If I can see the sort drop downs' do
      visit '/'
      click_on 'Reviews'

      expect(page).to have_select('sort_type', with_options: %w[Stars Likes Dislikes])
      expect(page).to have_select('sort_order', with_options: %w[Desc Asc])
    end

    specify 'If I can see the sort and reset buttons' do
      visit '/'
      click_on 'Reviews'

      expect(page).to have_button('Sort')
      expect(page).to have_link('Reset')
    end

    specify 'If I can sort by Likes in Desc order ' do
      visit '/'
      click_on 'Reviews'

      select 'Stars', from: 'sort[type]'

      click_on 'Sort'

      expect(page).to have_selector('div.card.review', count: 3)

      expect(page.all('div.card.review')[0]).to have_content('R1')
      expect(page.all('div.card.review')[1]).to have_content('R2')
      expect(page.all('div.card.review')[2]).to have_content('R3')
    end

    specify 'If I can sort by Likes in Desc order ' do
      visit '/'
      click_on 'Reviews'

      select 'Likes', from: 'sort[type]'

      click_on 'Sort'

      expect(page).to have_selector('div.card.review', count: 3)

      expect(page.all('div.card.review')[0]).to have_content('R2')
      expect(page.all('div.card.review')[1]).to have_content('R3')
      expect(page.all('div.card.review')[2]).to have_content('R1')
    end

    specify 'If I can sort by Likes in Desc order ' do
      visit '/'
      click_on 'Reviews'

      select 'Dislikes', from: 'sort[type]'

      click_on 'Sort'

      expect(page).to have_selector('div.card.review', count: 3)

      expect(page.all('div.card.review')[0]).to have_content('R3')
      expect(page.all('div.card.review')[1]).to have_content('R1')
      expect(page.all('div.card.review')[2]).to have_content('R2')
    end

    specify 'If I can sort by Stars in Asc order ' do
      visit '/'
      click_on 'Reviews'

      select 'Stars', from: 'sort[type]'
      select 'Asc', from: 'sort[order]'

      click_on 'Sort'

      expect(page).to have_selector('div.card.review', count: 3)

      expect(page.all('div.card.review')[0]).to have_content('R3')
      expect(page.all('div.card.review')[1]).to have_content('R2')
      expect(page.all('div.card.review')[2]).to have_content('R1')
    end

    specify 'If I can sort by Likes in Asc order ' do
      visit '/'
      click_on 'Reviews'

      select 'Likes', from: 'sort[type]'
      select 'Asc', from: 'sort[order]'

      click_on 'Sort'

      expect(page).to have_selector('div.card.review', count: 3)

      expect(page.all('div.card.review')[0]).to have_content('R1')
      expect(page.all('div.card.review')[1]).to have_content('R3')
      expect(page.all('div.card.review')[2]).to have_content('R2')
    end

    specify 'If I can sort by Dislikes in Asc order ' do
      visit '/'
      click_on 'Reviews'

      select 'Dislikes', from: 'sort[type]'
      select 'Asc', from: 'sort[order]'

      click_on 'Sort'

      expect(page).to have_selector('div.card.review', count: 3)

      expect(page.all('div.card.review')[0]).to have_content('R2')
      expect(page.all('div.card.review')[1]).to have_content('R1')
      expect(page.all('div.card.review')[2]).to have_content('R3')
    end

    specify 'If I reset it should be in normal order ' do
      visit '/'
      click_on 'Reviews'

      click_on 'Reset'

      expect(page).to have_selector('div.card.review', count: 3)

      expect(page.all('div.card.review')[0]).to have_content('R1')
      expect(page.all('div.card.review')[1]).to have_content('R2')
      expect(page.all('div.card.review')[2]).to have_content('R3')
    end

    specify 'If I sort and then reset it should be in normal order ' do
      visit '/'
      click_on 'Reviews'

      select 'Likes', from: 'sort[type]'
      select 'Asc', from: 'sort[order]'

      click_on 'Sort'

      click_on 'Reset'

      expect(page).to have_selector('div.card.review', count: 3)

      expect(page.all('div.card.review')[0]).to have_content('R1')
      expect(page.all('div.card.review')[1]).to have_content('R2')
      expect(page.all('div.card.review')[2]).to have_content('R3')
    end

    specify 'I can edit it' do
      visit '/'
      click_on 'Reviews'

      visit review_path(review1)

      click_on 'Edit'

      fill_in 'Content', with: 'An edited review'

      click_on 'Save'

      expect(page).to have_content('An edited review')

      click_on 'Reviews'

      expect(page.all('div.card.review')[2]).to have_content('An edited review')
      expect(page.all('div.card.review')[0]).to have_content('R2')
      expect(page.all('div.card.review')[1]).to have_content('R3')
    end

    specify 'I can edit it' do
      visit '/'
      click_on 'Reviews'

      visit review_path(review1)

      click_on 'Edit'

      fill_in 'Content', with: 'An edited review'

      click_on 'Save'

      expect(page).to have_content('An edited review')

      click_on 'Reviews'

      expect(page.all('div.card.review')[2]).to have_content('An edited review')
      expect(page.all('div.card.review')[0]).to have_content('R2')
      expect(page.all('div.card.review')[1]).to have_content('R3')
    end

    specify 'If I try to edit it and it fails it tells me' do
      allow_any_instance_of(Review).to receive(:valid?).and_return(false)

      visit '/'
      click_on 'Reviews'

      visit review_path(review1)

      click_on 'Edit'

      fill_in 'Content', with: 'An edited review'

      click_on 'Save'

      expect(page).to have_content('An edited review')

      click_on 'Reviews'

      expect(page).to_not have_content('An edited review')
      expect(page).to have_content('R1')
      expect(page).to have_content('R2')
      expect(page).to have_content('R3')
    end

    specify 'I can delete it' do
      visit '/'
      click_on 'Reviews'

      visit review_path(review1)

      click_on 'Destroy'

      click_on 'Reviews'

      expect(page).to_not have_content('An edited review')
      expect(page).to have_content('R2')
      expect(page).to have_content('R3')
    end
  end
end
