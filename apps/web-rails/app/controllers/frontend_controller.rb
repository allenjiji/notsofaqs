# frozen_string_literal: true

# Controller to serve frontend applications based on subdomain and path
class FrontendController < ApplicationController
  # Skip CSRF protection for frontend serving
  skip_before_action :verify_authenticity_token, only: [:admin_dashboard, :tenant_dashboard, :hosted_chat, :landing]

  def admin_dashboard
    serve_frontend('admin-dashboard')
  end

  def tenant_dashboard
    serve_frontend('tenant-dashboard')
  end

  def hosted_chat
    serve_frontend('hosted-chat')
  end

  def landing
    # For now, redirect to a default tenant or show a simple landing page
    # You can customize this later
    render plain: "Welcome to GetAskAway.com - AI-Powered FAQ Platform", status: :ok
  end

  private

  def serve_frontend(app_name)
    # Try to serve the built frontend application
    frontend_path = Rails.root.join('public', app_name, 'index.html')

    if File.exist?(frontend_path)
      render file: frontend_path, layout: false
    else
      # Fallback: serve a simple message indicating the frontend needs to be built
      render plain: "#{app_name.humanize} is being built. Please check back later.", status: :service_unavailable
    end
  end
end
