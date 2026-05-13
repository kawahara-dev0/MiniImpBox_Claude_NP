class Suggestion < ApplicationRecord
  STATUSES = %w[new reviewing planned done declined].freeze

  validates :title,  presence: true, length: { maximum: 100 }
  validates :body,   presence: true, length: { maximum: 2000 }
  validates :submitter_name,    length: { maximum: 50  }, allow_blank: true
  validates :submitter_contact, length: { maximum: 200 }, allow_blank: true
  validates :status, inclusion: { in: STATUSES }

  scope :recent, -> { order(created_at: :desc) }

  def display_name
    submitter_name.presence || "Anonymous"
  end
end
