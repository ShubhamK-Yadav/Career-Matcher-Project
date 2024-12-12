# app/services/feature_service.rb
class FeatureService
  def initialize(base_url)
    @base_url = base_url
  end

  def update_feature_shares(features)
    features.each do |feature_id|
      feature = Feature.find(feature_id)
      feature.increment(:shares, 1)
      feature.save
    end
  end

  def prepare_sharing_urls(features)
    chosen_features = Feature.find(features).pluck(:name)
    body_features = chosen_features.join(' | ')

    subject = 'Check out Career Tree'
    body_start = 'Its got amazing features such as:'
    body_end = "Check it out at #{@base_url}"

    email_url = "mailto:replaceme@example.org?" \
                "subject=#{subject}" \
                "&body=#{URI.encode_www_form_component("#{body_start}\n#{body_features}\n#{body_end}")}"

    twitter_url = "https://twitter.com/intent/tweet?" \
                  "text=#{URI.encode_www_form_component("#{subject}\n#{body_start}\n#{body_features}\n#{body_end}")}"

    navigator_share = {
      title: subject,
      text: "#{body_start}\n#{body_features}\n#{body_end}",
      url: @base_url
    }

    { email_url:, twitter_url:, navigator_share: }
  end
end
