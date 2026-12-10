class TimeslotParser
  DAYS = %w[Mon Tue Wed Thu Fri Sat].freeze

  DAY_PATTERNS = [
    [ /th(?:urs?)?/i, "Thu" ],
    [ /sat/i,         "Sat" ],
    [ /mon/i,         "Mon" ],
    [ /tue(?:s)?/i,   "Tue" ],
    [ /wed/i,         "Wed" ],
    [ /fri/i,         "Fri" ]
  ].freeze

  SINGLE_DAY_MAP = {
    "m" => "Mon",
    "t" => "Tue",
    "w" => "Wed",
    "f" => "Fri",
    "s" => "Sat"
  }.freeze

  def self.parse(raw)
    text = raw.to_s.strip
    return nil if text.blank?

    time_match = text.match(/(\d{1,2}):(\d{2})\s*(am|pm)?\s*[-–to]+\s*(\d{1,2}):(\d{2})\s*(am|pm)?/i)
    return nil unless time_match

    days_part = text[0...time_match.begin(0)].to_s.strip
    days = extract_days(days_part)
    return nil if days.empty?

    start_h, start_m, start_mer, end_h, end_m, end_mer = time_match.captures
    start_min = to_minutes(start_h.to_i, start_m.to_i, start_mer, end_mer)
    end_min = to_minutes(end_h.to_i, end_m.to_i, end_mer, nil)

    # If end looks earlier than start (e.g. "10:30-12:00PM" vs "1:00-2:30"), adjust PM inference
    end_min += 12 * 60 if end_min <= start_min && end_mer.blank? && end_h.to_i < 12

    return nil if start_min.nil? || end_min.nil? || end_min <= start_min

    { days: days, start_min: start_min, end_min: end_min }
  end

  def self.overlap?(slot_a, slot_b)
    a = parse(slot_a)
    b = parse(slot_b)
    return false unless a && b
    return false if (a[:days] & b[:days]).empty?

    a[:start_min] < b[:end_min] && b[:start_min] < a[:end_min]
  end

  def self.format_minutes(total_minutes)
    h = (total_minutes / 60) % 24
    m = total_minutes % 60
    mer = h >= 12 ? "PM" : "AM"
    h12 = h % 12
    h12 = 12 if h12.zero?
    format("%d:%02d %s", h12, m, mer)
  end

  def self.extract_days(days_part)
    return [] if days_part.blank?

    found = []
    remaining = days_part.dup

    DAY_PATTERNS.each do |pattern, day|
      if remaining.match?(pattern)
        found << day
        remaining.gsub!(pattern, " ")
      end
    end

    remaining.downcase.scan(/[mtwfs]/).each do |letter|
      day = SINGLE_DAY_MAP[letter]
      found << day if day
    end

    DAYS.select { |d| found.include?(d) }
  end

  def self.to_minutes(hour, minute, meridiem, fallback_meridiem)
    return nil if hour < 1 || hour > 23 || minute < 0 || minute > 59

    mer = meridiem&.downcase
    if mer == "pm"
      hour += 12 if hour < 12
    elsif mer == "am"
      hour = 0 if hour == 12
    elsif fallback_meridiem&.downcase == "pm" && hour < 7
      hour += 12
    elsif hour >= 1 && hour <= 6
      # University classes between 1:00 and 6:59 without AM/PM are afternoon classes
      hour += 12
    end

    (hour * 60) + minute
  end
end
