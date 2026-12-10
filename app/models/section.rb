class Section < ApplicationRecord
  DEFAULT_CAPACITY = 40

  belongs_to :subject, counter_cache: :section_count
  belongs_to :laboratory, optional: true
  has_many :classlists, dependent: :destroy
  has_many :students, through: :classlists

  validates :max_capacity, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validate :no_room_or_lab_schedule_conflict

  def display_name
    [ subject&.name, name ].compact_blank.join(" - ")
  end

  def capacity
    max_capacity.presence || DEFAULT_CAPACITY
  end

  def enrolled_count
    classlists.loaded? ? classlists.size : student_count.to_i
  end

  def seats_remaining
    [ capacity - enrolled_count, 0 ].max
  end

  def full?
    enrolled_count >= capacity
  end

  def occupancy_percent
    return 0 if capacity <= 0

    [ ((enrolled_count.to_f / capacity) * 100).round, 100 ].min
  end

  def effective_location
    laboratory&.name.presence || room.presence
  end

  def self.ransackable_attributes(auth_object = nil)
    %w[name room timeslot]
  end

  private

  def no_room_or_lab_schedule_conflict
    return if timeslot.blank? || TimeslotParser.parse(timeslot).nil?

    candidates = Section.where.not(id: id).where.not(timeslot: [ nil, "" ])

    if laboratory_id.present?
      lab_conflict = candidates.where(laboratory_id: laboratory_id).find do |other|
        TimeslotParser.overlap?(timeslot, other.timeslot)
      end
      if lab_conflict
        errors.add(:timeslot, "conflicts with #{lab_conflict.display_name} in #{laboratory&.name || 'the same laboratory'} (#{lab_conflict.timeslot})")
        return
      end
    end

    return if room.blank?

    normalized_room = room.strip.downcase
    room_conflict = candidates.where("LOWER(TRIM(room)) = ?", normalized_room).find do |other|
      TimeslotParser.overlap?(timeslot, other.timeslot)
    end
    if room_conflict
      errors.add(:timeslot, "conflicts with #{room_conflict.display_name} in #{room} (#{room_conflict.timeslot})")
    end
  end
end
