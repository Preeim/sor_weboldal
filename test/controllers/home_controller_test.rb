require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "should get root page" do
    get root_path
    assert_response :success
    assert_select "h1", "Kézműves Sör Webshop és Receptmegosztó"
    assert_nil session[:user]
  end
end
