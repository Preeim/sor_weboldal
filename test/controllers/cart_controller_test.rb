require "test_helper"

class CartControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = users(:gabor)
    post login_path, params: { username: @user.username, password: "titok" }
  end

  test "should get cart" do
    get cart_path
    assert_response :success
    assert_select "h2", "Kosár és Fizetés"
  end

  test "should update quantity" do
    item = cart_items(:gabor_ipa)
    patch update_cart_quantity_path(item), params: { quantity: 5 }
    assert_redirected_to cart_path
    assert_equal 5, item.reload.quantity
  end

  test "should remove item from cart" do
    item = cart_items(:gabor_ipa)
    assert_difference("CartItem.count", -1) do
      delete remove_cart_item_path(item)
    end
    assert_redirected_to cart_path
  end
end
