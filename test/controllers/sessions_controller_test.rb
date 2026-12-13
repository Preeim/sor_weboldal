require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = users(:gabor)
  end

  test "login" do
    get login_path
    assert_response :success
    assert_nil session[:user]
    assert_select "h2", "Bejelentkezés"

    post login_path, params: { username: @user.username, password: "titok" }
    assert_response :redirect
    follow_redirect!
    assert_equal @user.id, session[:user]
  end

  test "invalid login" do
    get login_path
    assert_response :success

    post login_path, params: { username: @user.username, password: "rossz" }
    assert_response :redirect
    follow_redirect!
    assert_select "h2", "Bejelentkezés"
    assert_nil session[:user]
  end

  test "logout" do
    post login_path, params: { username: @user.username, password: "titok" }
    assert_not_nil session[:user]

    get logout_path
    assert_response :redirect
    follow_redirect!
    assert_select "h2", "Bejelentkezés"
    assert_nil session[:user]
  end
end
