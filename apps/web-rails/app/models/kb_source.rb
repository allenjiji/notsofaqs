class KbSource < ApplicationRecord
  enum :kind, { url: "url", pdf: "pdf", markdown: "markdown" } # string enum
  enum :status, { pending: "pending", ready: "ready", failed: "failed", ingesting: "ingesting" }, default: "pending"

  belongs_to :tenant
end
