# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Create tenant user for demo first (needed for ownership)
demo_user = User.find_or_create_by!(email: 'demo@demo.com') do |user|
  user.first_name = 'Demo'
  user.last_name = 'User'
  user.role = 'tenant_user'
  user.auth0_id = 'auth0|demo-user'
  user.active = true
end

# Create demo tenant with user as owner
demo_tenant = Tenant.find_or_create_by!(slug: 'demo') do |tenant|
  tenant.name = 'Demo Company'
  tenant.plan = 'free'
  tenant.status = 'active'
  tenant.primary_color = '#3b82f6'
  tenant.logo_url = 'https://via.placeholder.com/100x100/3b82f6/ffffff?text=Demo'
  tenant.domain_whitelist = [ 'localhost', '127.0.0.1', 'demo.getaskaway.com' ]
  tenant.user = demo_user
end

# Create API key for demo tenant
demo_api_key = ApiKey.find_or_create_by!(tenant: demo_tenant, public_key: 'pub_demo') do |api_key|
  api_key.secret_digest = BCrypt::Password.create('secret_demo')
  api_key.status = 'active'
end

# Create widget config for demo tenant
demo_widget_config = WidgetConfig.find_or_create_by!(tenant: demo_tenant) do |config|
  config.bubble_text = 'Ask AI'
  config.position = 'right'
  config.primary_color = '#3b82f6'
  config.secondary_color = '#1e40af'
  config.theme = {
    primary: '#3b82f6',
    secondary: '#1e40af',
    bg: '#ffffff',
    text: '#1f2937'
  }
end

# Create sample user for sample tenant
sample_user = User.find_or_create_by!(email: 'sample@sample.com') do |user|
  user.first_name = 'Sample'
  user.last_name = 'User'
  user.role = 'tenant_user'
  user.auth0_id = 'auth0|sample-user'
  user.active = true
end

# Create a sample tenant for testing with user as owner
sample_tenant = Tenant.find_or_create_by!(slug: 'sample') do |tenant|
  tenant.name = 'Sample Corp'
  tenant.plan = 'pro'
  tenant.status = 'active'
  tenant.primary_color = '#10b981'
  tenant.logo_url = 'https://via.placeholder.com/100x100/10b981/ffffff?text=Sample'
  tenant.domain_whitelist = [ 'sample.getaskaway.com', 'localhost' ]
  tenant.user = sample_user
end

# Create API key for sample tenant
sample_api_key = ApiKey.find_or_create_by!(tenant: sample_tenant, public_key: 'pub_sample') do |api_key|
  api_key.secret_digest = BCrypt::Password.create('secret_sample')
  api_key.status = 'active'
end

# Create widget config for sample tenant
sample_widget_config = WidgetConfig.find_or_create_by!(tenant: sample_tenant) do |config|
  config.bubble_text = 'Need Help?'
  config.position = 'left'
  config.primary_color = '#10b981'
  config.secondary_color = '#059669'
  config.theme = {
    primary: '#10b981',
    secondary: '#059669',
    bg: '#f0fdf4',
    text: '#064e3b'
  }
end

# Create admin user
admin_user = User.find_or_create_by!(email: 'admin@getaskaway.com') do |user|
  user.first_name = 'Admin'
  user.last_name = 'User'
  user.role = 'admin'
  user.auth0_id = 'auth0|admin-user'
  user.active = true
end

# Ensure demo tenant has demo_user as owner (update if needed)
demo_tenant.update!(user: demo_user) unless demo_tenant.user == demo_user

# Ensure sample tenant has sample_user as owner (update if needed)
sample_tenant.update!(user: sample_user) unless sample_tenant.user == sample_user

puts "✅ Seeded successfully!"
puts "Demo tenant: #{demo_tenant.slug} (#{demo_tenant.name})"
puts "Sample tenant: #{sample_tenant.slug} (#{sample_tenant.name})"
puts "Admin user: #{admin_user.email}"
puts "Demo user: #{demo_user.email}"
puts ""
puts "API Keys:"
puts "  Demo: #{demo_api_key.public_key}"
puts "  Sample: #{sample_api_key.public_key}"
