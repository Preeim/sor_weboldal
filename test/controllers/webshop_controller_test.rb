require "test_helper"

class WebshopControllerTest < ActionDispatch::IntegrationTest
  test "should get webshop and filter by style" do
    get webshop_path
    assert_response :success
    assert_select ".product-card", Product.count

    get webshop_path, params: { style: "IPA" }
    assert_response :success
    assert_select ".product-card", 1
  end

  test "guest cannot add to cart" do
    post add_to_cart_path, params: { product_id: products(:ipa).id }
    assert_redirected_to login_path
  end

  test "logged in user can add product to cart" do
    user = users(:komlo)
    post login_path, params: { username: user.username, password: "titok" }

    assert_difference("user.cart_items.count", 1) do
      post add_to_cart_path, params: { product_id: products(:stout).id }
    end
    assert_redirected_to webshop_path
  end
end
