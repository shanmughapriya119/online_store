# app/controllers/application_controller.rb
class ApplicationController < ActionController::Base
  before_action :track_behavior
  before_action :check_risk_and_mfa

  skip_before_action :verify_authenticity_token, if: :omniauth_request?

  private

  def track_behavior
    return unless user_signed_in?
    
    # BehavioralTrackingJob.perform_later(
    #   current_user.id,
    #   request.remote_ip,
    #   request.user_agent,
    #   session[:device_fingerprint],
    #   extract_behavioral_metrics
    # )

    #p "------------#{session}--------"
    #p session[:device_fingerprint]
    fingerprint = generate_device_fingerprint

    session = current_user.user_sessions.find_or_initialize_by(session_token: fingerprint)
    session.assign_attributes(
      ip_address: request.remote_ip,
      user_agent: request.user_agent,
      device_fingerprint: fingerprint,
      last_activity_at: Time.current,
      behavioral_metrics: extract_behavioral_metrics
    )
    session.login_at ||= Time.current
    session.save!

    current_user.user_behavior_pattern.update_pattern(session)
  end

  def generate_device_fingerprint
     factors = [
      request.user_agent,
      request.ip,
      request.accept_language,
      Time.now.to_i.to_s
    ].join('|')
    
    Digest::SHA256.hexdigest(factors)
  end

  def omniauth_request?
    # Allow POST requests to OmniAuth endpoints
    request.path.start_with?('/users/auth') && request.post?
  end

  def check_risk_and_mfa
    return unless user_signed_in? && request.format.html?
    
    if session[:mfa_verified_at] && session[:mfa_verified_at] < 30.minutes.ago
      session[:mfa_verified] = false
      session[:mfa_verified_at] = nil
    end
    
    if high_risk_activity? && !session[:mfa_verified]
      session[:return_to] = request.referer
      redirect_to mfa_verification_path and return
    end
  end

  def high_risk_activity?
    return false unless risky_actions?
    
    risk_service = MlRiskScoringService.new(
      current_user, 
      request, 
      session[:behavioral_data] || {}
    )
    
    risk_service.high_risk?
  end

  def risky_actions?
    controller_name == 'orders' && action_name.in?(%w[new create]) ||
    controller_name == 'cart_items' && action_name.in?(%w[create update]) && params[:quantity].to_i > 5
  end

  def extract_behavioral_metrics
    #p session[:behavioral_data]['cart_total']
    p "++++++++++++++++++++++++++++++++++"
    {
      browsing_speed: calculate_browsing_speed,
      page_sequence: request.referer,
      timestamp: Time.current,
      action: "#{controller_name}##{action_name}",
      login_time: session[:login_time] || Time.current.to_s,
      cart_total: session[:behavioral_data].present? ? session[:behavioral_data]["cart_total"] : nil
    }
  end

  def calculate_browsing_speed
    last_request_time = session[:last_request_time]
    session[:last_request_time] = Time.current.to_f
    
    return nil unless last_request_time
    
    Time.current.to_f - last_request_time
  end

  def after_sign_in_path_for(resource)
    session[:login_time] = Time.current.to_s
    session[:mfa_verified] = false
    session[:mfa_verified_at] = nil
    root_path
  end
end