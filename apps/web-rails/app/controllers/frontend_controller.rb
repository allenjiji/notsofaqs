# frozen_string_literal: true

# Controller to serve frontend applications based on subdomain and path
class FrontendController < ApplicationController
  # No CSRF protection needed for serving static frontend content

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
    serve_frontend('landing-page')
  end

  def serve_asset
    # Extract app name and asset path from the request
    path_parts = request.path.split('/')
    app_name = path_parts[1] # e.g., 'landing-page'
    asset_path = path_parts[3..-1].join('/') # e.g., 'index-BkrMarmH.css'

    asset_file = Rails.root.join('public', app_name, 'assets', asset_path)

    if File.exist?(asset_file)
      # Determine content type based on file extension
      content_type = case File.extname(asset_file)
      when '.css'
        'text/css'
      when '.js'
        'application/javascript'
      when '.png'
        'image/png'
      when '.jpg', '.jpeg'
        'image/jpeg'
      when '.svg'
        'image/svg+xml'
      else
        'application/octet-stream'
      end

      send_file asset_file, type: content_type, disposition: 'inline'
    else
      render plain: 'Asset not found', status: :not_found
    end
  end

  def serve_static_asset
    # Serve static assets like favicons, robots.txt, etc.
    filename = request.path[1..-1] # Remove leading slash

    # Try to find the asset in any of the frontend app directories
    frontend_apps = ['landing-page', 'admin-dashboard', 'tenant-dashboard', 'hosted-chat']

    frontend_apps.each do |app_name|
      asset_file = Rails.root.join('public', app_name, filename)
      if File.exist?(asset_file)
        # Determine content type based on file extension
        content_type = case File.extname(asset_file)
        when '.svg'
          'image/svg+xml'
        when '.ico'
          'image/x-icon'
        when '.txt'
          'text/plain'
        when '.png'
          'image/png'
        when '.jpg', '.jpeg'
          'image/jpeg'
        else
          'application/octet-stream'
        end

        return send_file asset_file, type: content_type, disposition: 'inline'
      end
    end

    # If not found in any frontend app, return 404
    render plain: 'Asset not found', status: :not_found
  end

  private

  def serve_frontend(app_name)
    # Try to serve the built frontend application
    frontend_path = Rails.root.join('public', app_name, 'index.html')

    if File.exist?(frontend_path)
      # Read the HTML content and fix asset paths
      html_content = File.read(frontend_path)

      # Replace asset paths to include the app name prefix
      html_content = html_content.gsub('/assets/', "/#{app_name}/assets/")

      render html: html_content.html_safe, layout: false
    else
      # Fallback: serve a simple message indicating the frontend needs to be built
      render plain: "#{app_name.humanize} is being built. Please check back later.", status: :service_unavailable
    end
  end
end
