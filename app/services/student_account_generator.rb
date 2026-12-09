class StudentAccountGenerator
  EMAIL_DOMAIN = "myadnu.local"
  DEFAULT_PASSWORD = "Student12345!"

  PREFIXES = %w[mr mrs ms miss mx dr prof rev hon amb sen rep pres gov fr].freeze
  SUFFIXES = %w[jr sr ii iii iv v phd md esq].freeze
  SURNAME_PARTICLES = %w[
    de del dela la las los san santa santo sta sto
    van von da di dos du st mc mac
  ].freeze

  def self.parse_full_name(full_name)
    tokens = full_name.to_s.strip.split(/\s+/)
    tokens.shift while tokens.size > 1 && PREFIXES.include?(normalize_token(tokens.first))
    tokens.pop while tokens.size > 1 && SUFFIXES.include?(normalize_token(tokens.last))

    return { first_name: nil, middle_name: nil, last_name: nil } if tokens.empty?
    return { first_name: tokens.first, middle_name: nil, last_name: nil } if tokens.size == 1

    surname_start = tokens.size - 1
    while surname_start > 1 && SURNAME_PARTICLES.include?(normalize_token(tokens[surname_start - 1]))
      surname_start -= 1
    end

    given_tokens = tokens[0...surname_start]
    last_name = tokens[surname_start..].join(" ")
    first_name = given_tokens.first
    middle_name = given_tokens[1..]&.join(" ").presence

    {
      first_name: first_name,
      middle_name: middle_name,
      last_name: last_name
    }
  end

  def self.generate_email(first_name:, middle_name: nil, last_name:, fallback_id: nil)
    given_words = [ first_name, middle_name ]
      .compact_blank
      .flat_map { |part| clean_words(part) }

    initials = given_words.map { |word| word[0] }.join
    surname = clean_words(last_name).join
    base = surname.present? ? "#{initials}#{surname}" : given_words.join
    base = "student#{fallback_id}" if base.blank?

    candidate = "#{base}@#{EMAIL_DOMAIN}"
    suffix = 2
    while User.exists?(email: candidate)
      candidate = "#{base}#{suffix}@#{EMAIL_DOMAIN}"
      suffix += 1
    end

    candidate
  end

  def self.create_for!(student)
    return student.user if student.user.present?

    email = generate_email(
      first_name: student.first_name,
      middle_name: student.middle_name,
      last_name: student.last_name,
      fallback_id: student.id
    )

    User.transaction do
      user = User.create!(
        email: email,
        password: DEFAULT_PASSWORD,
        password_confirmation: DEFAULT_PASSWORD,
        role: "student"
      )
      student.update_columns(user_id: user.id)
      student.association(:user).target = user
      user
    end
  end

  def self.clean_words(value)
    ActiveSupport::Inflector.transliterate(value.to_s)
      .downcase
      .gsub(/[^a-z\s-]/, "")
      .split(/[\s-]+/)
      .reject(&:blank?)
  end

  def self.normalize_token(token)
    ActiveSupport::Inflector.transliterate(token.to_s).downcase.gsub(/[^a-z]/, "")
  end
end
