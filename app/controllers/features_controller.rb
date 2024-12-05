# frozen_string_literal: true

# The Features Controller
class FeaturesController < ApplicationController
  # authorize_resource class: false
  skip_before_action :authenticate_user!, only: %i[share new_share visit]

  def share
    authorize! :share, :feature
    @features = Feature.all_ordered
    @selected_features = params[:selected] || []
    @selected_features = Feature.find(@selected_features)
    @selected_features = @features.map { |feature|  }

    puts @selected_features
  end

  def new_share # rubocop:disable Metrics/AbcSize,Metrics/MethodLength
    authorize! :share, :feature

    features_chosen = params[:share][:features]
    features_chosen = features_chosen.reject { |feature| feature.strip.empty? }
    features_chosen.each do |current_feature|
      feature = Feature.find(current_feature)
      feature.increment(:shares, 1)
      feature.save
    end

    @chosen_features = Feature.find(features_chosen).pluck(:name)

    @mailto_email = 'replaceme@example.org'
    @mailto_subject = 'Check out Career Tree'

    @mailto_body = 'Its got amazing features such as: '
    @mailto_body += @chosen_features.join(' | ')

    render :share
  end

  def visit
    authorize! :share, :feature
    selected_feature = params[:selected]
    feature = Feature.find(selected_feature)
    feature.increment(:visits, 1)
    feature.save

    redirect_to :landing_page_pricing
  end
end
