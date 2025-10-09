class KbSource < ApplicationRecord
  enum :kind, { url: "url", pdf: "pdf", markdown: "markdown" } # string enum
  enum :status, { pending: "pending", ready: "ready", failed: "failed", ingesting: "ingesting" }, default: "pending"

  belongs_to :tenant

  validates :kind, presence: true
  validate :validate_source_data

  scope :from_neetoform, -> { where("metadata->>'source' = ?", 'neetoform') }
  scope :by_submission_id, ->(submission_id) { where("metadata->>'submission_id' = ?", submission_id) }

  def neetoform_source?
    metadata&.dig("source") == "neetoform"
  end

  def submission_id
    metadata&.dig("submission_id")
  end

  def file_name
    metadata&.dig("file_name")
  end

  def content
    metadata&.dig("content")
  end

  def display_name
    if neetoform_source?
      file_name.presence || url.presence || "NeetoForm Submission"
    else
      filename.presence || url.presence || "Unknown Source"
    end
  end

  private

  def validate_source_data
    case kind
    when "url"
      errors.add(:url, "can't be blank") if url.blank?
    when "pdf", "markdown"
      if neetoform_source?
        # For NeetoForm sources, we need either URL (for files) or content (for text)
        if url.blank? && content.blank?
          errors.add(:base, "NeetoForm source must have either URL or content")
        end
      else
        # For non-NeetoForm sources, we need filename
        errors.add(:filename, "can't be blank") if filename.blank?
      end
    end
  end
end
