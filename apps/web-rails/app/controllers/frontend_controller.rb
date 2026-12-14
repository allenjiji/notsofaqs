# frozen_string_literal: true

# Serves the compiled single-page frontends out of public/, chosen by subdomain.
#
# Every asset action takes a path segment from the URL and turns it into a
# filesystem lookup, so each one resolves the candidate path and confirms it is
# still inside the directory it is supposed to be inside before sending it.
class FrontendController < ApplicationController
  # Apps whose builds may be served. An app name that is not in this list is
  # never touched, so a crafted first path segment cannot reach other
  # directories under public/.
  SERVABLE_APPS = %w[
    landing-page
    admin-dashboard
    tenant-dashboard
    hosted-chat
    tenant-creation
  ].freeze

  CONTENT_TYPES = {
    ".css" => "text/css",
    ".js" => "application/javascript",
    ".mjs" => "application/javascript",
    ".json" => "application/json",
    ".map" => "application/json",
    ".png" => "image/png",
    ".jpg" => "image/jpeg",
    ".jpeg" => "image/jpeg",
    ".gif" => "image/gif",
    ".svg" => "image/svg+xml",
    ".ico" => "image/x-icon",
    ".webp" => "image/webp",
    ".woff" => "font/woff",
    ".woff2" => "font/woff2",
    ".ttf" => "font/ttf",
    ".txt" => "text/plain"
  }.freeze

  # Static files served from whichever app build happens to carry them.
  STATIC_FILES = %w[vite.svg favicon.ico robots.txt].freeze

  def admin_dashboard = serve_frontend("admin-dashboard")
  def tenant_dashboard = serve_frontend("tenant-dashboard")
  def hosted_chat = serve_frontend("hosted-chat")
  def landing = serve_frontend("landing-page")
  def tenant_creation = serve_frontend("tenant-creation")

  # GET /<app-name>/assets/*path
  def serve_asset
    app_name = request.path.split("/")[1]
    serve_app_asset(app_name, asset_path_after("assets"))
  end

  # GET /assets/*path and GET /ask/assets/*path on a tenant subdomain
  def serve_hosted_chat_asset
    serve_app_asset("hosted-chat", asset_path_after("assets"))
  end

  # GET /assets/*path and GET /manage/assets/*path on a tenant subdomain
  def serve_tenant_dashboard_asset
    serve_app_asset("tenant-dashboard", asset_path_after("assets"))
  end

  # GET /assets/*path on the admin subdomain
  def serve_admin_dashboard_asset
    serve_app_asset("admin-dashboard", asset_path_after("assets"))
  end

  # GET /favicon.ico and friends
  def serve_static_asset
    filename = File.basename(request.path)

    unless STATIC_FILES.include?(filename)
      return render plain: "Asset not found", status: :not_found
    end

    SERVABLE_APPS.each do |app_name|
      candidate = Rails.root.join("public", app_name, filename)
      return send_asset(candidate) if File.file?(candidate)
    end

    render plain: "Asset not found", status: :not_found
  end

  private

  # Everything after the final "assets" segment of the request path.
  #
  # The segment can sit at different depths (/assets/x, /ask/assets/x,
  # /manage/assets/x, /hosted-chat/assets/x), so anchor on the segment itself
  # rather than on a fixed index.
  def asset_path_after(marker)
    segments = request.path.split("/").reject(&:empty?)
    index = segments.rindex(marker)
    return nil unless index

    segments[(index + 1)..].to_a.join("/")
  end

  def serve_app_asset(app_name, asset_path)
    unless SERVABLE_APPS.include?(app_name) && asset_path.present?
      return render plain: "Asset not found", status: :not_found
    end

    root = Rails.root.join("public", app_name, "assets")
    file = safe_join(root, asset_path)

    return render plain: "Asset not found", status: :not_found unless file

    send_asset(file)
  end

  # Resolve `relative_path` under `root`, or nil if it escapes.
  #
  # Rack normalises most traversal attempts before routing, but this does not
  # rely on that: the resolved real path is compared against the resolved root,
  # which also covers symlinks pointing out of the tree.
  def safe_join(root, relative_path)
    return nil if relative_path.include?("\0")

    root_real = File.realpath(root)
    candidate = File.expand_path(File.join(root_real, relative_path))

    return nil unless candidate.start_with?("#{root_real}#{File::SEPARATOR}")
    return nil unless File.file?(candidate)
    return nil unless File.realpath(candidate).start_with?("#{root_real}#{File::SEPARATOR}")

    candidate
  rescue Errno::ENOENT, Errno::ENAMETOOLONG
    nil
  end

  def send_asset(file)
    content_type = CONTENT_TYPES.fetch(File.extname(file).downcase, "application/octet-stream")
    send_file file, type: content_type, disposition: "inline"
  end

  def serve_frontend(app_name)
    index = Rails.root.join("public", app_name, "index.html")

    if File.file?(index)
      send_file index, type: "text/html", disposition: "inline"
    else
      render plain: "#{app_name.humanize} is being built.", status: :service_unavailable
    end
  end
end
