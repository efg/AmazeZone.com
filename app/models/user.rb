class User < ApplicationRecord
  has_secure_password
  has_many :transactions
  has_many :credit_cards
  validates :email_address, presence: true, uniqueness: true

end
