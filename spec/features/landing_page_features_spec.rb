# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'As any user' do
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

    within('form') do
      check feature.name
    end

    click_on 'Share'
    expect(page).to have_content 'Sharing our solution'

    link = find('a')
    link.click

    expect(page).to have_content 'Career Tree'
  end
end
