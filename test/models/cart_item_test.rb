require "test_helper"

class CartItemTest < ActiveSupport::TestCase
  test "subtotal is price times quantity" do
    item = cart_items(:gabor_ipa)
    assert_equal 2580, item.subtotal
  end

  test "quantity must be greater than zero" do
    item = CartItem.new(user: users(:gabor), product: products(:lager), quantity: 0)
    assert_not item.save
  end
end
