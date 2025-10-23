require 'digest'

class User < ApplicationRecord
  attr_accessor :password, :current_password

  before_save :hash_password, if: :password_present?

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password,
            presence: true,
            length: { minimum: 8 },
            format: {
              with: /\A(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[\W_]).+\z/,
              message: "must include at least one uppercase letter, one lowercase letter, one number, and one special character"
            },
            on: :create
  validates :password,
            length: { minimum: 8 },
            format: {
              with: /\A(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[\W_]).+\z/,
              message: "must include at least one uppercase letter, one lowercase letter, one number, and one special character"
            },
            on: :update,
            if: :password_present?

  def hash_password
    if password.present?
      self.password_digest = Digest::SHA256.hexdigest(password)
    end
  end

  def authenticate(input_password)
    Digest::SHA256.hexdigest(input_password) == self.password_digest
  end

  private

  def password_present?
    password.present?
  end
end
