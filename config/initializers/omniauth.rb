# Allow OmniAuth to work without CSRF tokens in development
OmniAuth.config.allowed_request_methods = [:post, :get]
OmniAuth.config.silence_get_warning = true

# In development, you might want to disable CSRF protection for OmniAuth
if Rails.env.development?
  OmniAuth.config.request_validation_phase = false
end