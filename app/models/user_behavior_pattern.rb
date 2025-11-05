# app/models/user_behavior_pattern.rb
class UserBehaviorPattern < ApplicationRecord
  belongs_to :user

  before_save :update_timestamp

  def update_pattern(session_data)
    p '*****************************'
    p session_data
    p '*****************************'
    update!(
      avg_browsing_speed: calculate_avg_browsing_speed(session_data[:behavioral_metrics]['browsing_speed']),
      avg_cart_value: calculate_avg_cart_value(session_data[:behavioral_metrics]['cart_total']),
      common_login_hour: determine_common_login_hour,
      #typical_behavior: typical_behavior.merge(session_data),
      last_updated: Time.current
    )
  end

  private

  def calculate_avg_browsing_speed(new_speed)
    return new_speed.to_f if avg_browsing_speed.nil? || avg_browsing_speed.zero?
    (avg_browsing_speed + new_speed.to_f) / 2
  end

  def calculate_avg_cart_value(new_cart_value)
    return new_cart_value.to_f if avg_cart_value.nil? || avg_cart_value.zero?
    (avg_cart_value.to_f + new_cart_value.to_f) / 2
  end

  def determine_common_login_hour
    user.user_sessions.group_by_hour_of_day(:login_at).count.max_by(&:last)&.first || Time.current.hour
  end

  def update_timestamp
    self.last_updated = Time.current
  end
end