class CsvExporter
  FORMULA_PREFIXES = %w[= + - @].freeze

  def self.safe_cell(value)
    str = value.to_s
    FORMULA_PREFIXES.any? { |prefix| str.start_with?(prefix) } ? "'#{str}" : str
  end

  def self.encode_cell(value)
    str = safe_cell(value)
    if str.match?(/[,"\r\n]/)
      "\"#{str.gsub('"', '""')}\""
    else
      str
    end
  end

  def self.build_csv(rows)
    "#{rows.map { |row| row.map { |cell| encode_cell(cell) }.join(',') }.join("\r\n")}\r\n"
  end

  def self.students(records, include_tuition: false)
    headers = [ "Name", "First Name", "Middle Name", "Last Name", "Year Level", "Program", "Department", "Subjects", "Units", "GPA", "Email" ]
    headers << "Tuition Fee" if include_tuition
    rows = [ headers ]

    records.each do |student|
      row = [
        student.name,
        student.first_name,
        student.middle_name,
        student.last_name,
        student.year_level,
        student.program,
        student.department&.name,
        student.subjects_count,
        student.number_of_units,
        student.gpa,
        student.user&.email
      ]
      row << format("%.2f", student.tuition_fee.to_f) if include_tuition
      rows << row
    end

    build_csv(rows)
  end

  def self.section_roster(section)
    rows = [ [ "Section", "Subject", "Student Name", "Program", "Year Level", "Grade" ] ]
    section.classlists.includes(:student).each do |cl|
      rows << [
        section.name,
        section.subject&.name,
        cl.student&.name,
        cl.student&.program,
        cl.student&.year_level,
        cl.grade
      ]
    end
    build_csv(rows)
  end

  def self.teacher_payroll(teachers)
    rows = [ [ "Teacher", "Email", "Department", "Specialization", "Subjects", "Total Units", "Per Unit Rate", "Monthly Salary" ] ]
    teachers.each do |teacher|
      units = teacher.subjects.sum { |s| s.number_of_units.to_i }
      rows << [
        teacher.name,
        teacher.email,
        teacher.department&.name,
        teacher.specialization,
        teacher.subjects.size,
        units,
        format("%.2f", teacher.per_unit_rate.to_f),
        format("%.2f", teacher.monthly_salary.to_f)
      ]
    end
    build_csv(rows)
  end
end
