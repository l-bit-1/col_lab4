class DefaultAccountsEnsurer
  DEFAULT_ACCOUNTS = [
    { email: "admin@myadnu.local",   password: "Admin12345!",   role: "admin" },
    { email: "staff@myadnu.local",   password: "Staff12345!",   role: "staff" },
    { email: "student@myadnu.local", password: "Student12345!", role: "student" }
  ].freeze

  DEFAULT_EMAILS = DEFAULT_ACCOUNTS.map { |account| account[:email] }.freeze

  def self.ensure!
    return unless tables_ready?
    return if all_default_accounts_ready?

    DEFAULT_ACCOUNTS.each do |account|
      user = ensure_user!(account)
      ensure_student_profile!(user) if user.student?
    end
  rescue ActiveRecord::NoDatabaseError, ActiveRecord::ConnectionNotEstablished, ActiveRecord::StatementInvalid
    nil
  end

  def self.tables_ready?
    connection = ActiveRecord::Base.connection
    connection.data_source_exists?("users") &&
      connection.data_source_exists?("students") &&
      connection.data_source_exists?("departments") &&
      connection.column_exists?(:students, :user_id) &&
      connection.column_exists?(:students, :first_name) &&
      connection.column_exists?(:students, :last_name)
  end

  def self.all_default_accounts_ready?
    users = User.where(email: DEFAULT_EMAILS).index_by(&:email)
    return false unless users.size == DEFAULT_EMAILS.size

    student_user = users["student@myadnu.local"]
    student_user.present? && Student.exists?(user_id: student_user.id)
  end

  def self.ensure_user!(account)
    User.find_or_create_by!(email: account[:email]) do |user|
      user.password = account[:password]
      user.password_confirmation = account[:password]
      user.role = account[:role]
    end
  end

  def self.ensure_student_profile!(user)
    return if Student.exists?(user_id: user.id)

    department = Department.first || Department.create!(
      name: "General Studies",
      location: "Main Building"
    )

    Student.create!(
      first_name: "Default",
      last_name: "Student",
      year_level: 1,
      program: "BS Computer Science",
      department: department,
      user: user
    )
  end
end
