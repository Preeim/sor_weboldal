require "test_helper"

class OrderItemTest < ActiveSupport::TestCase
  test "subtotal equals unit_price times quantity" do
    item = order_items(:one)
    assert_equal 2580, item.subtotal
  end

  test "cannot save with zero quantity" do
    item = OrderItem.new(order: orders(:gabor_order), product: products(:ipa), quantity: 0, unit_price: 1290)
    assert_not item.save
  end
end
