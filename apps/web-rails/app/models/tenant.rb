class Tenant < ApplicationRecord
  belongs_to :user
  has_many :api_keys, dependent: :destroy
  has_one  :widget_config, dependent: :destroy
  has_many :kb_sources, dependent: :destroy
  has_many :conversations, dependent: :destroy

  validates :slug, presence: true, uniqueness: true
end
