require "test_helper"

class OrdersControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = users(:gabor)
    post login_path, params: { username: @user.username, password: "titok" }
  end

  test "should get previous orders" do
    get orders_path
    assert_response :success
    assert_select "h2", "Korábbi megrendeléseim"
  end

  test "should show own order" do
    get order_path(orders(:gabor_order))
    assert_response :success
  end

  test "should create order from cart" do
    assert_difference("Order.count", 1) do
      post orders_path, params: {
        order: {
          customer_name: @user.username,
          email: @user.email,
          shipping_address: @user.shipping_address,
          billing_address: @user.shipping_address,
          payment_method: "Bankkártyás teszt fizetés"
        }
      }
    end
    assert_response :redirect
    assert_equal 0, @user.cart_items.count
  end
end
