require "digest/sha1"
require "securerandom"

class User < ApplicationRecord
  attr_accessor :password

  enum :role, [ :registered, :admin ]

  has_many :recipes, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :cart_items, dependent: :destroy
  has_many :orders, dependent: :destroy

  validates :username, presence: true, uniqueness: true
  validates :email, presence: true, uniqueness: true
  validates :password, presence: true, confirmation: true, if: :password_required?

  before_save :encrypt_password

  def self.encrypt(pass, salt)
    Digest::SHA1.hexdigest(pass.to_s + salt.to_s)
  end

  def encrypt_password
    return if password.blank?

    if new_record? || salt.blank?
      self.salt = SecureRandom.base64(16)
    end
    self.encrypted_password = User.encrypt(password, salt)
  end

  def self.authenticate(username, password)
    user = User.where(username: username).take
    user && user.authenticated?(password) ? user : nil
  end

  def authenticated?(password)
    encrypted_password == User.encrypt(password, salt)
  end

  def password_required?
    new_record? || !password.blank?
  end

  def role_label
    admin? ? "Adminisztrátor" : "Regisztrált felhasználó"
  end
end
