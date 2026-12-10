class ActivityLog < ApplicationRecord
  belongs_to :user, optional: true

  validates :action, :summary, presence: true

  scope :recent, ->(limit = 25) { includes(:user).order(created_at: :desc).limit(limit) }

  def self.record!(user:, action:, summary:, target: nil)
    create!(
      user: user,
      action: action.to_s,
      summary: summary.to_s.truncate(255),
      target_type: target&.class&.name,
      target_id: target&.id
    )
  rescue StandardError => e
    Rails.logger.warn("ActivityLog failed: #{e.message}")
    nil
  end
end
