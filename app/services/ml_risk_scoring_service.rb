# app/services/ml_risk_scoring_service.rb
class MlRiskScoringService
  RISK_THRESHOLD = 0.5

  def initialize(user, request, session_data = {})
    @user = user
    @request = request
    @session_data = session_data
    @features = extract_features
  end

  def calculate_risk_score
    prediction = RiskPredictionModel.predict(@features)
    store_prediction_data(prediction)
    prediction
  end

  def high_risk?
    p "^^^^^^^^^^^^^^^^^^^"
    p calculate_risk_score
    calculate_risk_score > RISK_THRESHOLD
  end

  private

  def extract_features
    user_pattern = @user.user_behavior_pattern
    
    {
      # User behavior features
      session_duration: calculate_session_duration,
      pages_visited: @session_data[:pages_visited].to_i,
      browsing_speed: @session_data[:browsing_speed].to_f,
      
      # Purchase behavior features
      cart_total: @session_data[:cart_total].to_f,
      items_in_cart: @session_data[:items_in_cart].to_i,
      unusual_quantity: calculate_unusual_quantity,
      
      # Temporal features
      hour_of_day: Time.current.hour,
      day_of_week: Time.current.wday,
      is_weekend: [0, 6].include?(Time.current.wday) ? 1 : 0,
      
      # Device and location features
      ip_velocity: calculate_ip_velocity,
      device_consistency: calculate_device_consistency,
      
      # Historical features
      avg_order_value: calculate_avg_order_value,
      order_frequency: calculate_order_frequency,
      
      # Comparative features
      browsing_speed_deviation: calculate_deviation(
        @session_data[:browsing_speed].to_f, 
        user_pattern&.avg_browsing_speed.to_f
      ),
      usual_login_time: (user_pattern&.common_login_hour == Time.current.hour) ? 0 : 1,
      
      # Behavioral anomalies
      login_anomaly: calculate_login_anomaly,
      browsing_sequence_anomaly: calculate_browsing_anomaly
    }
  end

  def calculate_session_duration
    return 0 unless @session_data[:login_time]
    Time.current - Time.parse(@session_data[:login_time])
  end

  def calculate_unusual_quantity
    cart_items = @user.cart_items.includes(:product)
    return 0 if cart_items.empty?
    
    avg_quantity = cart_items.average(:quantity).to_f
    current_quantity = cart_items.sum(:quantity).to_f
    
    current_quantity > (avg_quantity * 3) ? 1 : 0
  end

  def calculate_ip_velocity
    recent_sessions = @user.user_sessions.where('login_at > ?', 1.hour.ago)
    unique_ips = recent_sessions.pluck(:ip_address).uniq.count
    
    case unique_ips
    when 0..1 then 0.0
    when 2 then 0.3
    when 3 then 0.6
    else 1.0
    end
  end

  def calculate_device_consistency
    current_fingerprint = @session_data[:device_fingerprint]
    return 0.0 unless current_fingerprint

    familiar_devices = @user.user_sessions
                           .where('login_at > ?', 30.days.ago)
                           .pluck(:device_fingerprint)
                           .uniq

    familiar_devices.include?(current_fingerprint) ? 0.0 : 0.8
  end

  def calculate_avg_order_value
    @user.orders.average(:total_amount).to_f
  end

  def calculate_order_frequency
    @user.orders.where('created_at > ?', 30.days.ago).count
  end

  def calculate_deviation(current, average)
    return 0 if average.zero?
    [(current - average).abs / average, 1.0].min
  end

  def calculate_login_anomaly
    usual_hours = [9, 10, 11, 12, 13, 14, 15, 16, 17] # 9 AM - 5 PM
    usual_hours.include?(Time.current.hour) ? 0 : 1
  end

  def calculate_browsing_anomaly
    @session_data[:browsing_speed].to_f < 0.5 ? 1 : 0 # Too fast browsing
  end

  def store_prediction_data(prediction)
    RiskPrediction.create!(
      user: @user,
      risk_score: prediction,
      features: @features,
      model_version: 'v1.0'
    )
  end
end