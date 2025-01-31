class User < ApplicationRecord
  has_secure_password
  has_many :credit_card
  has_many :transaction

  validates :email_address, presence: true, uniqueness: true
end
