class Resource < ApplicationRecord
  belongs_to :track
  has_many :resource_units, -> { order(:position) }, dependent: :destroy

  validates :title, presence: true

  # Virtual attributes for import functionality
  attr_accessor :course_outline, :default_duration

  def total_duration
    resource_units.sum(:duration_minutes) || 0
  end

  def units_count
    resource_units.count
  end

  def completed_units_count
    resource_units.completed.count
  end

  def progress_percentage
    return 0 if units_count.zero?
    (completed_units_count.to_f / units_count * 100).round
  end
end
