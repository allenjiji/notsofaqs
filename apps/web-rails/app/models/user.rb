# frozen_string_literal: true

class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :jwt_authenticatable, jwt_revocation_strategy: JwtDenylist

  # Associations
  belongs_to :tenant, optional: true

  # Validations
  validates :email, presence: true, uniqueness: true
  validates :first_name, presence: true
  validates :last_name, presence: true

  # Scopes
  scope :active, -> { where(active: true) }
  scope :admins, -> { where(role: 'admin') }
  scope :tenant_users, -> { where(role: 'tenant_user') }

  # Methods
  def full_name
    "#{first_name} #{last_name}"
  end

  def admin?
    role == 'admin'
  end

  def tenant_user?
    role == 'tenant_user'
  end

  def active?
    active == true
  end

  def can_manage_tenant?(tenant)
    admin? || (tenant_user? && self.tenant == tenant)
  end

  def can_access_tenant?(tenant)
    admin? || (tenant_user? && self.tenant == tenant)
  end
end
