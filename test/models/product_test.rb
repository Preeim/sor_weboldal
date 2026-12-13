require "test_helper"

class ProductTest < ActiveSupport::TestCase
  test "valid product saves" do
    p = Product.new(name: "Teszt Sör", style: "IPA", abv: 5.5, ibu: 40, price: 1100)
    assert p.save
  end

  test "cannot save product without name" do
    p = Product.new(style: "IPA", abv: 5.5, ibu: 40, price: 1100)
    assert_not p.save
  end

  test "cannot save product with non-positive price" do
    p = Product.new(name: "Ingyen Sör", style: "Lager", abv: 4.5, ibu: 20, price: 0)
    assert_not p.save
  end
end
