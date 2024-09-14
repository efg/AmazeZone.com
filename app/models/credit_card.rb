class CreditCard < ApplicationRecord
  belongs_to :user
  has_many :transcations
end
