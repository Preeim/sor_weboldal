require "test_helper"

class CommentTest < ActiveSupport::TestCase
  test "cannot save comment without text" do
    c = Comment.new(user: users(:gabor), recipe: recipes(:citrus_ipa), rating: 5, text: "")
    assert_not c.save
  end

  test "rating must be between 1 and 5" do
    c = Comment.new(user: users(:gabor), recipe: recipes(:citrus_ipa), rating: 6, text: "Túl magas")
    assert_not c.save
  end
end
