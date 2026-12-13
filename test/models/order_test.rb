require "test_helper"

class OrderTest < ActiveSupport::TestCase
  test "total price and count" do
    order = orders(:gabor_order)
    assert_equal 2, order.total_count
    assert_equal 2580, order.total_price
  end

  test "create_from_cart creates order and empties cart" do
    user = users(:gabor)
    order = Order.create_from_cart!(
      user: user,
      attributes: {
        customer_name: user.username,
        email: user.email,
        shipping_address: user.shipping_address,
        payment_method: "Bankkártyás teszt fizetés"
      }
    )

    assert order.persisted?
    assert_equal 1, order.order_items.count
    assert_equal 0, user.cart_items.count
  end

  test "create_from_cart fails with empty cart" do
    user = users(:komlo)
    order = Order.create_from_cart!(
      user: user,
      attributes: { shipping_address: "Budapest" }
    )

    assert_not order.persisted?
  end
end
