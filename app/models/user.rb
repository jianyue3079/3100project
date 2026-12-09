class User < ApplicationRecord
  belongs_to :facility, optional: true
  has_many :claims, foreign_key: :claimant_id, inverse_of: :claimant, dependent: :restrict_with_exception
  has_secure_password

  enum :role, { member: 0, staff: 1 }, validate: true
  normalizes :email, with: ->(email) { email.strip.downcase }
  validates :email, presence: true, uniqueness: true, length: { maximum: 254 }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :facility, presence: true, if: :staff?
  validates :facility, absence: true, if: :member?
end
