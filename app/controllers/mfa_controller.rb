# app/controllers/mfa_controller.rb
class MfaController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_mfa_required, only: [:verification, :verify]

  def verification
    send_mfa_code unless current_user.active_mfa_token
  end

  def verify
    if current_user.verify_mfa_code(params[:code])
      handle_successful_verification
    else
      handle_failed_verification
    end
  end

  def resend_code
    send_mfa_code
    redirect_to mfa_verification_path, notice: 'New verification code sent to your email'
  end

  private

  def ensure_mfa_required
    # unless session[:require_mfa_verification]
    #   redirect_to root_path, alert: 'MFA verification not required'
    # end
  end

  def send_mfa_code
    code = current_user.generate_mfa_code
    MfaMailer.with(user: current_user, code: code).send_mfa_code.deliver_now
  end

  def handle_successful_verification
    p "****************((((()))))"
    p session[:return_to]
    session[:mfa_verified] = true
    session[:mfa_verified_at] = Time.current
    session[:require_mfa_verification] = false
    
    return_to_path = session[:return_to] || root_path
    session[:return_to] = nil
    
    redirect_to return_to_path, notice: 'Verification successful'
  end

  def handle_failed_verification
    flash.now[:alert] = 'Invalid verification code. Please try again.'
    render :verification
  end
end