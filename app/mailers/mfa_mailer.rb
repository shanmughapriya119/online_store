# app/mailers/mfa_mailer.rb
class MfaMailer < ApplicationMailer
  default from: 'noreply@onlinestore.com'

  def send_mfa_code
    @user = params[:user]
    @code = params[:code]
    @expires_in = 10

    mail(
      to: @user.email,
      subject: "Your Verification Code - Online Store"
    )
  end
end