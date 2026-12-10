class Classlist < ApplicationRecord
  GRADE_OPTIONS = %w[1.00 1.25 1.50 1.75 2.00 2.25 2.50 2.75 3.00 5.00 INC DRP].freeze

  belongs_to :section, counter_cache: :student_count
  belongs_to :student

  validates :student_id, uniqueness: { scope: :section_id, message: "is already enrolled in this section" }
  validates :grade, inclusion: { in: GRADE_OPTIONS }, allow_blank: true
  validate :section_has_capacity, if: -> { new_record? || will_save_change_to_section_id? }
  validate :no_student_schedule_conflict, if: -> { new_record? || will_save_change_to_section_id? || will_save_change_to_student_id? }

  after_create :student_enrolled
  after_destroy :student_dropped
  after_update :enrollment_was_edited

  def numeric_grade
    return nil if grade.blank?
    return nil unless grade.match?(/\A\d+(?:\.\d+)?\z/)

    grade.to_f
  end

  def grade_status
    return "In progress" if grade.blank?
    return "Incomplete" if grade == "INC"
    return "Dropped" if grade == "DRP"

    num = numeric_grade
    return "In progress" unless num

    num <= 3.0 ? "Passed" : "Failed"
  end

  private

  def subject
    section.subject
  end

  def section_has_capacity
    return unless section

    current_count = section.classlists.where.not(id: id).count
    if current_count >= section.capacity
      errors.add(:section_id, "#{section.display_name} is already full (#{section.capacity}/#{section.capacity} seats)")
    end
  end

  def no_student_schedule_conflict
    return unless student && section&.timeslot.present?
    return if TimeslotParser.parse(section.timeslot).nil?

    existing = student.classlists.includes(section: :subject).where.not(id: id)
    conflict = existing.find do |other|
      other.section&.timeslot.present? && TimeslotParser.overlap?(section.timeslot, other.section.timeslot)
    end

    if conflict
      errors.add(:section_id, "schedule (#{section.timeslot}) conflicts with #{conflict.section.display_name} (#{conflict.section.timeslot})")
    end
  end

  def student_enrolled
    add_subject_to(student, subject)
  end

  def student_dropped
    return if destroyed_by_association&.active_record == Student

    remove_subject_from(student, subject)
  end

  def enrollment_was_edited
    return unless saved_change_to_section_id? || saved_change_to_student_id?

    old_student = Student.find_by(id: student_id_before_last_save)
    old_section = Section.find_by(id: section_id_before_last_save)
    remove_subject_from(old_student, old_section.subject) if old_student && old_section
    add_subject_to(student, subject)
  end

  def add_subject_to(a_student, a_subject)
    return unless a_student && a_subject

    units = a_subject.number_of_units.to_i
    rate = a_subject.per_unit_rate.to_f

    a_student.reload
    a_student.subjects_count = a_student.subjects_count.to_i + 1
    a_student.number_of_units = a_student.number_of_units.to_i + units
    a_student.tuition_fee = a_student.tuition_fee.to_f + (units * rate)
    a_student.save!
  end

  def remove_subject_from(a_student, a_subject)
    return unless a_student && a_subject

    units = a_subject.number_of_units.to_i
    rate = a_subject.per_unit_rate.to_f

    a_student.reload
    a_student.subjects_count = [ a_student.subjects_count.to_i - 1, 0 ].max
    a_student.number_of_units = [ a_student.number_of_units.to_i - units, 0 ].max
    a_student.tuition_fee = [ a_student.tuition_fee.to_f - (units * rate), 0.0 ].max
    a_student.save!
  end
end
