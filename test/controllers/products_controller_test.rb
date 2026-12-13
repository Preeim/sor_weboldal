require "test_helper"

class ProductsControllerTest < ActionDispatch::IntegrationTest
  test "non-admin cannot access products admin" do
    user = users(:gabor)
    post login_path, params: { username: user.username, password: "titok" }

    get products_path
    assert_redirected_to root_path
  end

  test "admin can list, create and delete products" do
    admin = users(:admin)
    post login_path, params: { username: admin.username, password: "titok" }

    get products_path
    assert_response :success

    assert_difference("Product.count", 1) do
      post products_path, params: {
        product: { name: "Admin IPA", style: "IPA", abv: 6.0, ibu: 50, price: 1350 }
      }
    end
    assert_redirected_to products_path

    created = Product.find_by!(name: "Admin IPA")
    assert_difference("Product.count", -1) do
      delete product_path(created)
    end
    assert_redirected_to products_path
  end
end
