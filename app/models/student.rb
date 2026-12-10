class Student < ApplicationRecord
  belongs_to :user, optional: true

  belongs_to :department, counter_cache: :students_count
  has_many :classlists, dependent: :destroy
  has_many :sections, through: :classlists

  before_validation :sync_name_fields
  validates :first_name, :last_name, presence: true

  after_create :create_default_user_account, unless: -> { user_id.present? }
  after_destroy :destroy_student_user

  def gpa
    entries = classlists.loaded? ? classlists : classlists.includes(section: :subject)
    total_weighted = 0.0
    total_units = 0

    entries.each do |cl|
      num = cl.numeric_grade
      next unless num

      units = cl.section&.subject&.number_of_units.to_i
      units = 1 if units <= 0
      total_weighted += num * units
      total_units += units
    end

    return nil if total_units.zero?

    (total_weighted / total_units).round(2)
  end

  def academic_standing
    value = gpa
    return nil unless value

    if value <= 1.75
      { label: "Dean's Lister", tone: "gold" }
    elsif value <= 3.0
      { label: "Good Standing", tone: "navy" }
    else
      { label: "Academic Warning", tone: "danger" }
    end
  end

  def self.ransackable_attributes(auth_object = nil)
    %w[name first_name middle_name last_name year_level program department_id number_of_units tuition_fee subjects_count]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[sections department]
  end

  private

  def sync_name_fields
    self.first_name = first_name.to_s.strip.presence
    self.middle_name = middle_name.to_s.strip.presence
    self.last_name = last_name.to_s.strip.presence

    if first_name.blank? && last_name.blank? && name.present?
      parts = StudentAccountGenerator.parse_full_name(name)
      self.first_name = parts[:first_name]
      self.middle_name = parts[:middle_name]
      self.last_name = parts[:last_name]
    end

    if first_name.present? || last_name.present?
      self.name = [ first_name, middle_name, last_name ].compact_blank.join(" ")
    end
  end

  def create_default_user_account
    StudentAccountGenerator.create_for!(self)
  end

  def destroy_student_user
    user.destroy if user&.student?
  end
end
