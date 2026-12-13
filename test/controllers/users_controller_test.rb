require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  test "should get registration page" do
    get new_user_path
    assert_response :success
    assert_select "h2", "Új felhasználó regisztrációja"
  end

  test "should register new user" do
    assert_difference("User.count", 1) do
      post register_path, params: {
        user: {
          username: "uj_tesztelo",
          email: "uj_tesztelo@pelda.hu",
          password: "titok",
          password_confirmation: "titok"
        }
      }
    end
    assert_redirected_to root_path
    assert_not_nil session[:user]
  end

  test "guest cannot open profile edit" do
    get profile_path(users(:gabor))
    assert_redirected_to login_path
  end

  test "logged in user can update own profile" do
    user = users(:gabor)
    post login_path, params: { username: user.username, password: "titok" }

    patch update_profile_path(user), params: {
      user: {
        username: user.username,
        email: user.email,
        shipping_address: "1111 Budapest, Új cím 1."
      }
    }
    assert_redirected_to profile_path(user)
    assert_equal "1111 Budapest, Új cím 1.", user.reload.shipping_address
  end
end
