class Conversation < ApplicationRecord
  belongs_to :tenant
  has_many :messages, dependent: :destroy
end

