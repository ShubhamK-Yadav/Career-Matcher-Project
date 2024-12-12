# frozen_string_literal: true

# Service class for features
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

    {
      email_url: prepare_email_url(body_features),
      twitter_url: prepare_twitter_url(body_features),
      navigator_share: prepare_navigator_share(body_features)
    }
  end

  def prepare_email_url(body_features)
    subject = 'Check out Career Tree'
    body = "Its got amazing features such as:\n#{body_features}\nCheck it out at #{@base_url}"

    'mailto:replaceme@example.org?' \
      "subject=#{subject}" \
      "&body=#{URI.encode_www_form_component(body)}"
  end

  def prepare_twitter_url(body_features)
    text = "Check out Career Tree\nIts got amazing features such as:\n#{body_features}\nCheck it out at #{@base_url}"

    'https://twitter.com/intent/tweet?' \
      "text=#{URI.encode_www_form_component(text)}"
  end

  def prepare_navigator_share(body_features)
    {
      title: 'Check out Career Tree',
      text: "Its got amazing features such as:\n#{body_features}\nCheck it out at #{@base_url}",
      url: @base_url
    }
  end
end
