class HomeController < ApplicationController
  def index
    if current_user.student?
      student = current_user.student
      @cards = [
        { label: "My Profile",  count: student ? 1 : 0,                                                                              icon: "bi-person",     path: student ? student_path(student) : students_path },
        { label: "Department",  count: student&.department ? 1 : 0,                                                                  icon: "bi-building",   path: departments_path },
        { label: "Subjects",    count: student ? Subject.joins(sections: :classlists).where(classlists: { student_id: student.id }).distinct.count : 0, icon: "bi-book",       path: subjects_path },
        { label: "Sections",    count: student ? student.sections.distinct.count : 0,                                                icon: "bi-collection", path: sections_path },
        { label: "Class Lists", count: student ? student.classlists.count : 0,                                                       icon: "bi-list-check", path: classlists_path }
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
    end
  end
end
