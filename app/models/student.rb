class Student < ApplicationRecord
  belongs_to :user, optional: true

  belongs_to :department, counter_cache: :students_count
  has_many :classlists, dependent: :destroy
  has_many :sections, through: :classlists

  after_destroy :destroy_student_user

  def self.ransackable_attributes(auth_object = nil)
    %w[name year_level program]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[sections]
  end

  private

  def destroy_student_user
    user.destroy if user&.student?
  end
end
