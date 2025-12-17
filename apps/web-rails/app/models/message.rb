class Message < ApplicationRecord
  enum :role, { user: "user", assistant: "assistant", system: "system" }

  belongs_to :conversation
end
