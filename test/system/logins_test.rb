require "application_system_test_case"

class LoginsTest < ApplicationSystemTestCase
  test "login browse webshop and logout" do
    visit login_path
    assert_selector "h2", text: "Bejelentkezés"

    fill_in "username", with: "sorfozo_gabor"
    fill_in "password", with: "titok"
    click_button "Belépés"

    assert_selector ".flash-notice", text: "Sikeres bejelentkezés"
    assert_selector ".user-status-box", text: "sorfozo_gabor"

    click_link "Webshop"
    assert_selector "h2", text: "Webshop"
    assert_selector ".product-card", minimum: 1

    click_link "Kijelentkezés"
    assert_selector "h2", text: "Bejelentkezés"
  end
end
