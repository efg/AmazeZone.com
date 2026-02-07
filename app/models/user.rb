class User < ApplicationRecord
  has_many :credit_cards
  has_many :transactions

  has_secure_password

  validates :email_address, presence: true, uniqueness: true
end
