# frozen_string_literal: true

class User < ApplicationRecord
  # Auth0 authentication only - no password authentication
  devise :omniauthable, omniauth_providers: [ :auth0 ]

  # Associations
  belongs_to :tenant, optional: true  # Membership relationship (user can be a member of a tenant)
  has_many :tenants, dependent: :destroy  # Ownership relationship (user can own multiple tenants)

  # Validations
  validates :email, presence: true, uniqueness: true
  validates :first_name, presence: true
  validates :last_name, presence: true

  # Scopes
  scope :active, -> { where(active: true) }
  scope :admins, -> { where(role: "admin") }
  scope :tenant_users, -> { where(role: "tenant_user") }

  # Methods
  def full_name
    "#{first_name} #{last_name}"
  end

  def admin?
    role == "admin"
  end

  def tenant_user?
    role == "tenant_user"
  end

  def active?
    active == true
  end

  def can_manage_tenant?(tenant)
    admin? || tenant.user == self
  end

  def can_access_tenant?(tenant)
    admin? || tenant.user == self
  end

  # Auth0 methods
  def self.from_auth0(auth0_user_info)
    user = find_or_initialize_by(auth0_id: auth0_user_info["sub"])

    user.assign_attributes(
      email: auth0_user_info["email"],
      first_name: auth0_user_info["given_name"] || auth0_user_info["name"]&.split&.first,
      last_name: auth0_user_info["family_name"] || auth0_user_info["name"]&.split&.last,
      auth0_id: auth0_user_info["sub"],
      auth0_picture: auth0_user_info["picture"],
      active: true
    )

    # Set default role if new user
    # Check if user should be admin based on email
    if AppConstants.admin_email?(user.email)
      user.role = "admin"
    else
      # Always set tenant_user role for non-admin users
      user.role = "tenant_user"
    end

    user.save!
    user
  end

  def update_from_auth0(auth0_user_info)
    update!(
      email: auth0_user_info["email"],
      first_name: auth0_user_info["given_name"] || auth0_user_info["name"]&.split&.first,
      last_name: auth0_user_info["family_name"] || auth0_user_info["name"]&.split&.last,
      auth0_picture: auth0_user_info["picture"]
    )
  end
end
