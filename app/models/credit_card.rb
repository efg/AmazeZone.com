class CreditCard < ApplicationRecord
  belongs_to user
  has_many :transaction
end
