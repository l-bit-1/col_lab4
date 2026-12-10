class StudentCsvImporter
  def self.import(file, default_department_id: nil)
    created = []
    errors = []

    departments_by_name = Department.all.index_by { |d| d.name.to_s.strip.downcase }
    fallback_department = Department.find_by(id: default_department_id)

    content = file.read.to_s.force_encoding("UTF-8")
    content = content.sub(/\A\uFEFF/, "")

    parsed_rows = parse_csv(content)
    return { created: [], errors: [ "CSV file is empty." ] } if parsed_rows.empty?

    headers = parsed_rows.shift.map { |h| h.to_s.strip.downcase.gsub(/\s+/, "_") }

    parsed_rows.each_with_index do |values, index|
      next if values.all? { |v| v.to_s.strip.empty? }

      line_no = index + 2
      row = {}
      headers.each_with_index { |key, col_idx| row[key] = values[col_idx] }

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
  end

  def self.parse_csv(text)
    rows = []
    row = []
    field = +""
    in_quotes = false
    i = 0
    len = text.length

    while i < len
      ch = text[i]
      if in_quotes
        if ch == '"'
          if i + 1 < len && text[i + 1] == '"'
            field << '"'
            i += 1
          else
            in_quotes = false
          end
        else
          field << ch
        end
      elsif ch == '"'
        in_quotes = true
      elsif ch == ","
        row << field
        field = +""
      elsif ch == "\r" || ch == "\n"
        i += 1 if ch == "\r" && i + 1 < len && text[i + 1] == "\n"
        row << field
        rows << row
        row = []
        field = +""
      else
        field << ch
      end
      i += 1
    end

    if !field.empty? || !row.empty?
      row << field
      rows << row
    end

    rows
  end
end
