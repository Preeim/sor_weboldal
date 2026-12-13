require "test_helper"

class ShoppingFlowTest < ActionDispatch::IntegrationTest
  test "full webshop cart and order workflow" do
    # 1. Főoldal megnyitása vendégként
    get root_path
    assert_response :success

    # 2. Belépés a teszt felhasználóval
    get login_path
    assert_response :success
    assert_nil session[:user]

    user = users(:komlo)
    post login_path, params: { username: user.username, password: "titok" }
    assert_response :redirect
    follow_redirect!
    assert_equal user.id, session[:user]

    # 3. Webshop megnyitása, szűrés és kosárba helyezés
    get webshop_path, params: { style: "Stout" }
    assert_response :success
    assert_select ".product-card", 1

    stout = products(:stout)
    post add_to_cart_path, params: { product_id: stout.id }
    assert_response :redirect
    follow_redirect!
    assert_equal 1, user.cart_items.count

    # 4. Kosár megtekintése és darabszám módosítása
    get cart_path
    assert_response :success
    cart_item = user.cart_items.first
    patch update_cart_quantity_path(cart_item), params: { quantity: 3 }
    assert_response :redirect
    follow_redirect!
    assert_equal 3, cart_item.reload.quantity

    # 5. Megrendelés leadása
    get new_order_path
    assert_response :success

    assert_difference("Order.count", 1) do
      post orders_path, params: {
        order: {
          customer_name: user.username,
          email: user.email,
          shipping_address: user.shipping_address,
          billing_address: user.shipping_address,
          payment_method: "Bankkártyás teszt fizetés",
          note: "Integrációs teszt rendelés"
        }
      }
    end
    assert_response :redirect
    follow_redirect!
    assert_response :success
    assert_select "h2", /Megrendelés részletei/
    assert_equal 0, user.cart_items.count

    # 6. Kijelentkezés
    get logout_path
    assert_response :redirect
    follow_redirect!
    assert_nil session[:user]
    assert_select "h2", "Bejelentkezés"
  end
end
