# frozen_string_literal: true

# The Features Controller
class FeaturesController < ApplicationController
  # authorize_resource class: false
  skip_before_action :authenticate_user!, only: %i[share new_share visit]
  before_action :set_page_title

  def share
    authorize! :share, :feature
    @features = Feature.all_ordered
    @selected_features = params[:selected] || []
    @selected_features = Feature.find(@selected_features)
  end

  def new_share
    authorize! :share, :feature

    features_chosen = params[:share][:features].reject(&:blank?)
    service = FeatureService.new(request.base_url)

    service.update_feature_shares(features_chosen)
    sharing_urls = service.prepare_sharing_urls(features_chosen)

    set_instance_variables_for_sharing(features_chosen, sharing_urls)
    render :share
  end

  def set_instance_variables_for_sharing(features_chosen, sharing_urls)
    @chosen_features = Feature.find(features_chosen).pluck(:name)
    @mailto_url = sharing_urls[:email_url]
    @twitter_url = sharing_urls[:twitter_url]
    @navigator_share = sharing_urls[:navigator_share]
  end

  def visit
    authorize! :share, :feature
    selected_feature = params[:selected]
    feature = Feature.find(selected_feature)
    feature.increment(:visits, 1)
    feature.save

    redirect_to :root
  end

  private

  def set_page_title
    @page_title = 'Share'
  end
end
