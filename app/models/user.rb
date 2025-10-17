require 'digest'

class User < ApplicationRecord
  attr_accessor :password, :password_digest
  before_save :hash_password
  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :password_digest, presence: true, length: { minimum: 8 }, on: :create

  def hash_password
    if password.present?
      self.password_digest = Digest::SHA256.hexdigest(password)
    end
  end

  def authenticate(input_password)
    Digest::SHA256.hexdigest(input_password) == self.password_digest
  end
end
