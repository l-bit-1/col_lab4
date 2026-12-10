require "csv"

class StudentCsvImporter
  def self.import(file, default_department_id: nil)
    created = []
    errors = []

    departments_by_name = Department.all.index_by { |d| d.name.to_s.strip.downcase }
    fallback_department = Department.find_by(id: default_department_id)

    content = file.read.to_s.force_encoding("UTF-8")
    content = content.sub(/\A\uFEFF/, "") # Strip UTF-8 BOM if present

    rows = CSV.parse(content, headers: true, header_converters: ->(h) { h.to_s.strip.downcase.gsub(/\s+/, "_") })

    rows.each_with_index do |row, index|
      line_no = index + 2
      first_name = row["first_name"].to_s.strip.presence
      middle_name = row["middle_name"].to_s.strip.presence
      last_name = row["last_name"].to_s.strip.presence
      full_name = row["name"].to_s.strip.presence

      dept_name = row["department"].to_s.strip.downcase
      department = departments_by_name[dept_name] || fallback_department

      unless department
        errors << "Row #{line_no}: unknown or missing department '#{row['department']}'."
        next
      end

      attrs = {
        first_name: first_name,
        middle_name: middle_name,
        last_name: last_name,
        name: full_name,
        program: row["program"].to_s.strip.presence,
        year_level: row["year_level"].to_s.strip.presence&.to_i,
        department: department
      }

      student = Student.new(attrs)
      if student.save
        created << student
      else
        errors << "Row #{line_no}: #{student.errors.full_messages.to_sentence}"
      end
    end

    { created: created, errors: errors }
  rescue CSV::MalformedCSVError => e
    { created: [], errors: [ "Invalid CSV format: #{e.message}" ] }
  end
end
