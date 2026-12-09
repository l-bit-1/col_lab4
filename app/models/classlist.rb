class Classlist < ApplicationRecord
  belongs_to :section, counter_cache: :student_count
  belongs_to :student

  validates :student_id, uniqueness: { scope: :section_id, message: "is already enrolled in this section" }

  after_create :student_enrolled
  after_destroy :student_dropped
  after_update :enrollment_was_edited

  private

  def subject
    section.subject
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
