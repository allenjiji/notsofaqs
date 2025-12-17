class ApiKey < ApplicationRecord
  belongs_to :tenant

  def secret_matches?(plain)
    BCrypt::Password.new(secret_digest) == plain
  end
end
