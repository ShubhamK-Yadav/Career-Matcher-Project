# frozen_string_literal: true

# The base Application Controller
class ApplicationController < ActionController::Base
  # Prevent CSRF attacks by raising an exception.
  # For APIs, you may want to use :null_session instead.
  protect_from_forgery with: :exception

  # Disabling caching will prevent sensitive information being stored in the
  # browser cache. If your app does not deal with sensitive information then it
  # may be worth enabling caching for performance.
  before_action :update_headers_to_disable_caching
  before_action :authenticate_user!

  rescue_from CanCan::AccessDenied do |exception|
    respond_to do |format|
      format.json { head :forbidden }
      format.html { redirect_to root_path, alert: exception.message }
    end
  end

  private

  def update_headers_to_disable_caching
    response.headers['Cache-Control'] = 'no-cache, no-cache="set-cookie", no-store, private, proxy-revalidate'
    response.headers['Pragma'] = 'no-cache'
    response.headers['Expires'] = '-1'
  end

  def after_sign_in_path_for(resource)
    set_flash_message! :alert, :warn_pwned if resource.respond_to?(:pwned?) && resource.pwned?
    super
  end

  def landing_page_journey
    journey_path = "#{params[:controller]}|#{params[:action]}"
    session['journey'] ||= []
    session[:journey].append(journey_path)
  end

  def landing_page_visit
    logger.info("Log Geolocation: request.remote_ip#{request.remote_ip}")
    country = GeolocationService.get_location_with_ip(request.remote_ip)
    logger.info("Log Geolocation: country#{country}")

    return if country.nil?

    GeolocationService.add_geolocation_visit(country)
  end
end
