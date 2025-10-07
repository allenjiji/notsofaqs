class Rack::Attack
  throttle("api/ip", limit: 60, period: 1.minute) { |req|
    req.ip if req.path.start_with?("/api/")
  }
end

Rails.application.config.middleware.use Rack::Attack
