# frozen_string_literal: true

# Service class to get a geolocation of request
class Geolocation
  def self.get_location_with_ip(ip_addr)
    return 'GB' if Rails.env.development? || Rails.env.test?

    result = Geocoder.search(ip_addr)
    result.first.country
  end

  def self.add_geolocation_visit(country)
    geolocation_record = GeolocationVisit.where(country: country).first_or_create(visits: 0)
    geolocation_record.increment(:visits, 1)
    geolocation_record.save
  end
end
