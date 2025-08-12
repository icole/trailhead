class User < ApplicationRecord
  has_secure_password
  has_many :tracks, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, presence: true, uniqueness: true
end
