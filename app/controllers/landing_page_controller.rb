# frozen_string_literal: true

# The Controller for the landing page
class LandingPageController < ApplicationController
  before_action :landing_page_journey
  before_action :landing_page_visit
  skip_before_action :authenticate_user!, only: %i[home pricing]
  def home
    @features = Feature.all_ordered
  end

  def product_service; end

  def pricing
    @plans = Plan.all.includes(:features)
  end
end
