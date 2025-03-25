# frozen_string_literal: true

require 'rails_helper'

RSpec.context 'Geolocation Visits' do
  specify 'After visiting the landing page my geolocation visit is logged' do
    visit '/'

    geolocation_visit = GeolocationVisit.all
    expect(geolocation_visit.size).to equal(1)
  end

  specify 'After visiting the landing page my geolocation visit is logged twice' do
    visit '/'
    visit '/'

    geolocation_visit = GeolocationVisit.all
    expect(geolocation_visit.size).to equal(2)
  end
end
