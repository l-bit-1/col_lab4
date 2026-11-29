class User < ApplicationRecord
  has_secure_password

  has_one :student, dependent: :nullify

  enum :role, { staff: "staff", admin: "admin", student: "student" }

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :email, presence: true, uniqueness: true,
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 6 }, allow_nil: true
end
