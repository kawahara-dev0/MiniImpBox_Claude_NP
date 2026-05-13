class Admin < ApplicationRecord
  has_secure_password

  validates :email,    presence: true, uniqueness: { case_sensitive: false }
  validates :password, length: { minimum: 8 }, allow_nil: true

  before_save { self.email = email.downcase }
end
