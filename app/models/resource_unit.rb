class ResourceUnit < ApplicationRecord
  belongs_to :resource

  validates :title, presence: true
  validates :position, presence: true, uniqueness: { scope: :resource_id }
  validates :required, inclusion: { in: [ true, false ] }

  scope :required, -> { where(required: true) }
  scope :optional, -> { where(required: false) }
  scope :completed, -> { where(completed: true) }
  scope :pending, -> { where(completed: false) }

  before_validation :set_position, on: :create

  def complete!
    update!(completed: true, completed_at: Time.current)
  end

  def uncomplete!
    update!(completed: false, completed_at: nil)
  end

  private

  def set_position
    return if position.present?
    self.position = (resource&.resource_units&.maximum(:position) || 0) + 1
  end
end
