# app/jobs/update_behavior_pattern_job.rb
# class UpdateBehaviorPatternJob < ApplicationJob
#   queue_as :default

#   def perform(user_id, session_data)
#     user = User.find(user_id)
#     user.user_behavior_pattern.update_pattern(session_data)
#   end
# end