require "test_helper"

class RecipeTest < ActiveSupport::TestCase
  test "cannot save recipe without name" do
    r = Recipe.new(user: users(:gabor), style: "IPA")
    assert_not r.save
  end

  test "average rating calculation" do
    recipe = recipes(:citrus_ipa)
    assert_equal 5.0, recipe.average_rating
  end
end
