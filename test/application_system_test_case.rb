require "test_helper"
require "fileutils"
require "capybara/selenium/driver"

# shortcut: Chrome 158 rejects the "*" origin that Capybara 3.40.0 passes to
# Storage.clearDataForOrigin in reset!, so clear the test server's origin instead.
# Remove once a Capybara release fixes teamcapybara/capybara#2865.
module ChromeResetClearsServerOrigin
  private

  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    super(cmd, params.merge(origin: Capybara.current_session.server.base_url))
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetClearsServerOrigin)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  Capybara.default_max_wait_time = 5
  chrome_binary = ENV["CHROME_BIN"] ||
    Dir[File.expand_path("~/.cache/selenium/chrome/linux64/*/chrome")].max ||
    Selenium::WebDriver::SeleniumManager.binary_paths("--browser", "chrome").fetch("browser_path")
  Selenium::WebDriver::Chrome::Service.driver_path = ENV["CHROMEDRIVER_BIN"] if ENV["CHROMEDRIVER_BIN"].present?

  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ] do |options|
    options.binary = chrome_binary if chrome_binary
    ENV["CHROME_ARGS"].to_s.split.each { |argument| options.add_argument(argument) }
  end

  setup do
    page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
    page.current_window.resize_to(1400, 1400)
  end

  def sign_in(user, wait: 6)
    visit new_session_path
    fill_in "Email address", with: user.email_address
    fill_in "Password", with: "password12345"
    click_button "Sign in"
    assert_selector "h1", text: "Choose a workspace", wait:
  end

  def choose_theme(theme)
    option = "[data-theme-value=#{theme}]"
    find(".account-trigger").click if has_css?(".account-trigger", wait: 0) && has_no_css?(option, wait: 0)
    find(option).click
  end

  def sign_out_from_menu
    find(".account-trigger").click if has_no_button?("Sign out", wait: 0)
    click_button "Sign out"
  end

  def assert_no_horizontal_overflow
    assert_equal page.evaluate_script("document.documentElement.clientWidth"),
      page.evaluate_script("document.documentElement.scrollWidth")
  end

  def assert_no_csp_violations
    assert_empty page.evaluate_script("Array.from(document.querySelectorAll('[style]')).map(element => element.tagName)")
    assert_empty page.evaluate_script("window.__navishaiCspViolations || []")
  end
end
