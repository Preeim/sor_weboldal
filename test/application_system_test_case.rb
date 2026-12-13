require "test_helper"
require "capybara/selenium/driver_specializations/chrome_driver"

# Capybara 3.40 + újabb Chrome verziók CDP kompatibilitása (reset! során)
module ChromeResetPatch
  def reset!
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError
    @browser&.manage&.delete_all_cookies
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetPatch)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :chrome, screen_size: [ 1400, 1400 ]
end
