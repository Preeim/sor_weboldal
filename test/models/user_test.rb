require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "cannot save user without username" do
    u = User.new(email: "uj@pelda.hu", password: "titok", password_confirmation: "titok")
    assert_not u.save, "Mentette a felhasználót felhasználónév nélkül"
  end

  test "cannot save user without email" do
    u = User.new(username: "uj_user", password: "titok", password_confirmation: "titok")
    assert_not u.save, "Mentette a felhasználót email nélkül"
  end

  test "cannot save user with existing username" do
    existing = users(:gabor)
    u = User.new(username: existing.username, email: "masik@pelda.hu", password: "titok", password_confirmation: "titok")
    assert_not u.save, "Mentette a felhasználót létező felhasználónévvel"
  end

  test "encryption matches sha1" do
    user = users(:gabor)
    assert_equal Digest::SHA1.hexdigest("titok" + user.salt), User.encrypt("titok", user.salt)
  end

  test "authenticate works with valid and invalid password" do
    user = users(:gabor)
    assert_equal user, User.authenticate(user.username, "titok")
    assert_nil User.authenticate(user.username, "hibas")
  end
end
