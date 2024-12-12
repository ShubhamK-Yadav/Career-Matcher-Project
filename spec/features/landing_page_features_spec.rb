# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'As any user' do # rubocop:disable Metrics/BlockLength
  let!(:feature) { FactoryBot.create(:feature) }
  after do
    Feature.delete_all
  end

  specify 'I can view all features on the home page' do
    visit '/'

    expect(Feature.all.count).not_to eq 0

    Feature.all.each do |f|
      expect(page).to have_content f.name
      expect(page).to have_content f.description
    end
  end

  specify 'I can share any feature from the share feature page' do
    visit share_path
    expect(page).to have_content feature.name

    check feature.name.to_s

    click_button 'Share'
    expect(page).to have_content 'Use the below links to share our features'
    expect(page).to have_content 'Email'
    expect(page).to have_content 'Twitter'
    
    # This is before the javascript runs, needs DOM javascript wait checking, but timebased checking doesn't work
    expect(page).to have_content 'Check out Career Tree'
  end

  specify 'I can share any feature from the share feature page' do
    visit '/'

    click_on feature.name.to_s
    visits = Feature.first.visits

    expect(visits).to equal(1)
  end
end
