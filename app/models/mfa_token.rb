# app/models/mfa_token.rb
class MfaToken < ApplicationRecord
  belongs_to :user

  validates :code, presence: true
  validates :expires_at, presence: true

  before_validation :generate_code, on: :create

  scope :valid, -> { where("expires_at > ? AND used = ?", Time.current, false) }

  def expired?
    expires_at <= Time.current
  end

  private

  def generate_code
    self.code ||= SecureRandom.random_number(1000000).to_s.rjust(6, '0')
    self.expires_at ||= 10.minutes.from_now
  end
end