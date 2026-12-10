class HomeController < ApplicationController
  def index
    if current_user.student?
      @student = current_user.student
      @using_default_password = current_user.authenticate(StudentAccountGenerator::DEFAULT_PASSWORD).present?
      @student_sections = @student ? @student.sections.includes(:laboratory, subject: { teacher: :department }).distinct.to_a : []
      @today_name = Date.current.strftime("%a")
      @todays_classes = build_todays_classes(@student_sections, @today_name)
      @my_instructors = @student_sections.map { |s| s.subject&.teacher }.compact.uniq.sort_by(&:name)

      @cards = [
        { label: "My Profile",  count: @student ? 1 : 0,                                                                              icon: "bi-person",     path: @student ? student_path(@student) : students_path },
        { label: "Department",  count: @student&.department ? 1 : 0,                                                                  icon: "bi-building",   path: departments_path },
        { label: "Subjects",    count: @student ? Subject.joins(sections: :classlists).where(classlists: { student_id: @student.id }).distinct.count : 0, icon: "bi-book",       path: subjects_path },
        { label: "Sections",    count: @student_sections.size,                                                                        icon: "bi-collection", path: sections_path },
        { label: "Class Lists", count: @student ? @student.classlists.count : 0,                                                      icon: "bi-list-check", path: classlists_path }
      ]
      @teachers = Teacher.none
      @recent_activity = ActivityLog.none
    else
      @cards = [
        { label: "Students",    count: Student.count,                           icon: "bi-people",       path: students_path,    new: new_student_path },
        { label: "Teachers",    count: Teacher.count,                           icon: "bi-person-badge", path: teachers_path,    new: new_teacher_path },
        { label: "Departments", count: Department.count,                        icon: "bi-building",     path: departments_path, new: new_department_path },
        { label: "Subjects",    count: Subject.count,                           icon: "bi-book",         path: subjects_path,    new: new_subject_path },
        { label: "Sections",    count: Section.count,                           icon: "bi-collection",   path: sections_path,    new: new_section_path },
        { label: "Class Lists", count: Classlist.distinct.count(:section_id),   icon: "bi-list-check",   path: classlists_path,  new: new_classlist_path }
      ]
      @teachers = Teacher.includes(:department).order(:name).limit(12)
      @recent_activity = admin? ? ActivityLog.recent(6) : ActivityLog.none

      if staff?
        @unenrolled_count = Student.where(subjects_count: 0).count
        @unenrolled_students = Student.includes(:department).where(subjects_count: 0).order(:name).limit(6)
        @crowded_sections = Section.includes(:subject, :laboratory)
                                   .select { |s| s.occupancy_percent >= 80 }
                                   .sort_by { |s| -s.occupancy_percent }
                                   .first(6)
        @pending_grades_count = Classlist.where(grade: [ nil, "" ]).count
        @my_recent_activity = ActivityLog.where(user_id: current_user.id).order(created_at: :desc).limit(8)
      end
    end
  end

  private

  def build_todays_classes(sections, day_name)
    sections.filter_map do |sec|
      parsed = TimeslotParser.parse(sec.timeslot)
      next unless parsed && parsed[:days].include?(day_name)

      { section: sec, start_min: parsed[:start_min], end_min: parsed[:end_min] }
    end.sort_by { |entry| entry[:start_min] }
  end
end
