# frozen_string_literal: true

RSpec.configure do |config|
  config.before(:each, js: true) do
    # Changes window size so elements can be clicked and rendered
    Capybara.current_session.driver.browser.manage.window.resize_to(1400, 1400)

    # Adds delay when starting test so turbo can catch up
    sleep 0.1
  end
end
