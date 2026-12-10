class TimetableIcsExporter
  ICS_DAY_MAP = {
    "Mon" => "MO",
    "Tue" => "TU",
    "Wed" => "WE",
    "Thu" => "TH",
    "Fri" => "FR",
    "Sat" => "SA"
  }.freeze

  WDAY_INDEX = {
    "Mon" => 1,
    "Tue" => 2,
    "Wed" => 3,
    "Thu" => 4,
    "Fri" => 5,
    "Sat" => 6
  }.freeze

  def self.generate(sections, calendar_name: "myADNU Larper Schedule")
    lines = [
      "BEGIN:VCALENDAR",
      "VERSION:2.0",
      "PRODID:-//myADNU Larper//Academic Schedule//EN",
      "CALSCALE:GREGORIAN",
      "X-WR-CALNAME:#{escape(calendar_name)}",
      "X-WR-TIMEZONE:Asia/Manila"
    ]

    today = Date.current
    stamp = Time.current.utc.strftime("%Y%m%dT%H%M%SZ")

    sections.each do |sec|
      parsed = TimeslotParser.parse(sec.timeslot)
      next unless parsed

      bydays = parsed[:days].filter_map { |d| ICS_DAY_MAP[d] }
      next if bydays.empty?

      first_date = next_date_for(today, parsed[:days])
      dtstart = format_local_datetime(first_date, parsed[:start_min])
      dtend = format_local_datetime(first_date, parsed[:end_min])
      summary = "#{sec.subject&.name || 'Class'} (#{sec.name})"
      location = sec.effective_location || "Ateneo de Naga University"
      instructor = sec.subject&.teacher&.name
      description = [ "Section: #{sec.name}", ("Instructor: #{instructor}" if instructor.present?), "Schedule: #{sec.timeslot}" ].compact.join("\\n")

      lines += [
        "BEGIN:VEVENT",
        "UID:section-#{sec.id}-#{first_date.strftime('%Y%m%d')}@myadnu.local",
        "DTSTAMP:#{stamp}",
        "DTSTART;TZID=Asia/Manila:#{dtstart}",
        "DTEND;TZID=Asia/Manila:#{dtend}",
        "RRULE:FREQ=WEEKLY;BYDAY=#{bydays.join(',')};COUNT=18",
        "SUMMARY:#{escape(summary)}",
        "LOCATION:#{escape(location)}",
        "DESCRIPTION:#{escape(description)}",
        "END:VEVENT"
      ]
    end

    lines << "END:VCALENDAR"
    "#{lines.join("\r\n")}\r\n"
  end

  def self.next_date_for(from_date, days)
    target_wdays = days.filter_map { |d| WDAY_INDEX[d] }
    (0..6).each do |offset|
      candidate = from_date + offset
      return candidate if target_wdays.include?(candidate.wday)
    end
    from_date
  end

  def self.format_local_datetime(date, total_minutes)
    hour = (total_minutes / 60) % 24
    minute = total_minutes % 60
    format("%sT%02d%02d00", date.strftime("%Y%m%d"), hour, minute)
  end

  def self.escape(value)
    value.to_s.gsub("\\", "\\\\").gsub(",", "\\,").gsub(";", "\\;").gsub(/\r?\n/, "\\n")
  end
end
