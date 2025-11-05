# app/models/user.rb
class User < ApplicationRecord
  require 'devise'
  
  devise :database_authenticatable, :registerable, :recoverable,
         :rememberable, :omniauthable,
         omniauth_providers: [:google_oauth2]

  has_many :cart_items, dependent: :destroy
  has_many :orders, dependent: :destroy
  has_many :user_sessions, dependent: :destroy
  has_many :mfa_tokens, dependent: :destroy
  has_one :user_behavior_pattern, dependent: :destroy
  has_many :risk_predictions, dependent: :destroy

  after_create :create_behavior_pattern

  def self.from_omniauth(auth)
    where(provider: auth.provider, uid: auth.uid).first_or_create do |user|
      user.email = auth.info.email
      user.password = Devise.friendly_token[0, 20]
      user.first_name = auth.info.first_name
      user.last_name = auth.info.last_name
    end
  end

  def generate_mfa_code
    code = SecureRandom.random_number(1000000).to_s.rjust(6, '0')
    mfa_tokens.create!(
      code: code,
      expires_at: 10.minutes.from_now
    )
    code
  end

  def verify_mfa_code(input_code)
    token = mfa_tokens.valid.where(code: input_code).first
    return false unless token
    token.update!(used: true)
    true
  end

  def active_mfa_token
    mfa_tokens.valid.first
  end

  def update_behavioral_data(session_data)
    update(behavioral_data: behavioral_data.merge(session_data))
  end

  private

  def create_behavior_pattern
    create_user_behavior_pattern!
  end
end