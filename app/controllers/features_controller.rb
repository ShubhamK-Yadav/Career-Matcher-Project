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

    @subject = 'Check out Career Tree'

    @body_start = 'Its got amazing features such as:'
    @body_features = @chosen_features.join(' | ')
    @body_end = 'Check it out at ' + request.base_url
    # Email
    @email = 'replaceme@example.org'
    @mailto_url = "mailto:#{@email}?" \
                  "subject=#{@subject}" \
                  "&body=#{URI.encode_uri_component @body_start}%0A" \
                  "#{URI.encode_uri_component @body_features}%0A" \
                  "#{URI.encode_uri_component @body_end}"

    # Twitter
    @twitter_url = 'https://twitter.com/intent/tweet?' \
                   "text=#{URI.encode_uri_component @subject}%0A" \
                   "#{URI.encode_uri_component @body_start}%0A" \
                   "#{URI.encode_uri_component @body_features}%0A" \
                    "#{URI.encode_uri_component @body_end}"

    # We create a javascript array for the navigator.share API
    # 
    @navigatorShare = {
      title: @subject,
      text: "#{@body_start}\n#{@body_features}\n#{@body_end}",
      url: request.base_url
    }

    render :share
  end

  def visit
    authorize! :share, :feature
    selected_feature = params[:selected]
    feature = Feature.find(selected_feature)
    feature.increment(:visits, 1)
    feature.save

    redirect_to :root
  end
end
