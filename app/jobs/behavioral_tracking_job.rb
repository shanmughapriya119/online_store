# app/jobs/behavioral_tracking_job.rb
# class BehavioralTrackingJob < ApplicationJob
#   queue_as :default

#   def perform(user_id, ip_address, user_agent, device_fingerprint, metrics)
#     user = User.find(user_id)
    
#     session = user.user_sessions.find_or_initialize_by(session_token: device_fingerprint)
#     session.assign_attributes(
#       ip_address: ip_address,
#       user_agent: user_agent,
#       device_fingerprint: device_fingerprint,
#       last_activity_at: Time.current,
#       behavioral_metrics: metrics
#     )
#     session.login_at ||= Time.current
#     session.save!

#     user.user_behavior_pattern.update_pattern(session_data)

#     # Update user behavior pattern
#     #UpdateBehaviorPatternJob.perform_later(user_id, metrics)
#   end
# end