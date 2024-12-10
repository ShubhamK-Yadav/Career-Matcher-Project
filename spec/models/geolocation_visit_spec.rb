# frozen_string_literal: true

# == Schema Information
#
# Table country: geolocation_visits
#
#  id         :bigint           not null, primary key
#  country    :string
#  visits     :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
require 'rails_helper'

RSpec.describe GeolocationVisit, type: :model do # rubocop:disable Metrics/BlockLength
  before do
    @country = 'GB'
  end

  after do
    GeolocationVisit.delete_all
  end

  it 'create GeolocationVisit' do
    @new_geolocation_visit = GeolocationVisit.create!(country: @country)
    expect(GeolocationVisit.all.count).to_not eq 0

    saved = GeolocationVisit.where(id: @new_geolocation_visit.id).first
    expect(saved).to_not eq nil

    expect(saved.country).to eq @country
  end

  it 'edit GeolocationVisit' do
    @new_geolocation_visit = GeolocationVisit.create!(country: @country)
    expect(GeolocationVisit.all.count).to_not eq 0

    saved = GeolocationVisit.where(id: @new_geolocation_visit.id).first
    expect(saved.country).to eq @country

    new_country = 'US'
    @new_geolocation_visit.country = new_country
    @new_geolocation_visit.save

    new_saved = GeolocationVisit.where(id: @new_geolocation_visit.id).first
    expect(new_saved.country).to eq new_country
  end

  it 'delete GeolocationVisit' do
    @new_geolocation_visit = GeolocationVisit.create!(country: @country)

    saved = GeolocationVisit.where(id: @new_geolocation_visit.id).first
    expect(saved).to_not eq nil
    saved.destroy
    saved = GeolocationVisit.where(id: @new_geolocation_visit.id).first
    expect(saved).to eq nil
  end
end
