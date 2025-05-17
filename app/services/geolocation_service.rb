# frozen_string_literal: true

# Service class to get a geolocation of request
class GeolocationService
  def self.get_location_with_ip(ip_addr)
    return 'GB' if Rails.env.development? || Rails.env.test?

    result = Geocoder.search(ip_addr)
    result.first.country
  end

  def self.add_geolocation_visit(country)
    GeolocationVisit.create(country: country)
  end
end
