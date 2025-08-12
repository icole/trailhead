class Track < ApplicationRecord
  belongs_to :user
  has_many :resources, dependent: :destroy
  has_many :resource_units, through: :resources

  validates :name, presence: true
  validates :status, presence: true, inclusion: { in: %w[active paused archived] }

  enum :status, { active: "active", paused: "paused", archived: "archived" }

  scope :active, -> { where(status: "active") }
  scope :paused, -> { where(status: "paused") }
  scope :archived, -> { where(status: "archived") }

  def progress_percentage
    total_units = resource_units.count
    return 0 if total_units.zero?

    completed_units = resource_units.completed.count
    (completed_units.to_f / total_units * 100).round
  end

  def total_units_count
    resource_units.count
  end

  def completed_units_count
    resource_units.completed.count
  end
end
