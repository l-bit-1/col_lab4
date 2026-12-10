class SearchController < ApplicationController
  before_action :require_staff_or_admin!

  def index
    q = params[:q].to_s.strip
    return render(json: []) if q.blank?

    pattern = "%#{ActiveRecord::Base.sanitize_sql_like(q.downcase)}%"
    results = []

    Student.where("LOWER(name) LIKE ?", pattern).order(:name).limit(5).each do |s|
      results << {
        name: s.name,
        subtitle: "#{s.program} · Year #{s.year_level}",
        url: student_path(s),
        group: "students"
      }
    end

    Teacher.includes(:department).where("LOWER(name) LIKE ?", pattern).order(:name).limit(4).each do |t|
      results << {
        name: t.name,
        subtitle: [ t.specialization, t.department&.name ].compact_blank.join(" · "),
        url: teacher_path(t),
        group: "teachers"
      }
    end

    Department.where("LOWER(name) LIKE ? OR LOWER(COALESCE(location, '')) LIKE ?", pattern, pattern).order(:name).limit(3).each do |d|
      results << {
        name: d.name,
        subtitle: d.location.presence || "No location set",
        url: department_path(d),
        group: "departments"
      }
    end

    Subject.includes(:teacher).where("LOWER(name) LIKE ?", pattern).order(:name).limit(3).each do |subj|
      results << {
        name: subj.name,
        subtitle: [ subj.teacher&.name, "#{subj.number_of_units} units" ].compact_blank.join(" · "),
        url: subject_path(subj),
        group: "subjects"
      }
    end

    Section.includes(:subject).where("LOWER(name) LIKE ? OR LOWER(COALESCE(room, '')) LIKE ?", pattern, pattern).order(:name).limit(3).each do |sec|
      results << {
        name: sec.name,
        subtitle: [ sec.subject&.name, sec.room, sec.timeslot ].compact_blank.join(" · "),
        url: section_path(sec),
        group: "sections"
      }
    end

    Laboratory.includes(:department).where("LOWER(name) LIKE ? OR LOWER(COALESCE(location, '')) LIKE ?", pattern, pattern).order(:name).limit(3).each do |lab|
      results << {
        name: lab.name,
        subtitle: [ lab.location, lab.department&.name ].compact_blank.join(" · "),
        url: laboratory_path(lab),
        group: "laboratories"
      }
    end

    render json: results
  end
end
