# frozen_string_literal: true

# Chrome 159+ rejects `Storage.clearDataForOrigin` with `origin: '*'`
# ("invalid argument: * is not a valid URL"), which Capybara 3.40.0 sends from
# ChromeDriver#reset! after every JS example. Clear cookies browser-wide and the
# remaining storage for the app's origin instead.
# Remove once Capybara ships a fix.
module CapybaraChromeResetPatch
  private

  def execute_cdp(cmd, params = {})
    return super unless cmd == 'Storage.clearDataForOrigin' && params[:origin] == '*'

    super('Network.clearBrowserCookies')
    origin = Capybara.app_host || Capybara.current_session.server&.base_url
    super(cmd, params.merge(origin:)) if origin
  end
end

require 'capybara/selenium/driver'
require 'capybara/selenium/driver_specializations/chrome_driver'
Capybara::Selenium::Driver::ChromeDriver.prepend(CapybaraChromeResetPatch)
