# Order matters: each group needs the one above it to exist first.
# departments -> teachers -> subjects -> sections -> students -> classlists

# 1. Departments
cpe = Department.find_or_create_by!(name: "Computer Engineering") do |d|
  d.location = "Engineering Building"
end

cs = Department.find_or_create_by!(name: "Computer Science") do |d|
  d.location = "Science Building"
end

# 2. Teachers (need a department)
ada = Teacher.find_or_create_by!(email: "ada.lovelace@example.com") do |t|
  t.name = "Ada Lovelace"
  t.specialization = "Algorithms"
  t.per_unit_rate = 1000
  t.department = cpe
end

alan = Teacher.find_or_create_by!(email: "alan.turing@example.com") do |t|
  t.name = "Alan Turing"
  t.specialization = "Theory of Computation"
  t.per_unit_rate = 1000
  t.department = cs
end

# 3. Subjects (need a teacher)
algo = Subject.find_or_create_by!(name: "Data Structures and Algorithms") do |s|
  s.teacher = ada
end

theory = Subject.find_or_create_by!(name: "Automata Theory") do |s|
  s.teacher = alan
end

# 4. Sections (need a subject)
sec_a = Section.find_or_create_by!(name: "DSA-A") do |s|
  s.room = "Room 101"
  s.timeslot = "MWF 9:00-10:00"
  s.subject = algo
end

sec_b = Section.find_or_create_by!(name: "AT-A") do |s|
  s.room = "Room 202"
  s.timeslot = "TTh 1:00-2:30"
  s.subject = theory
end

# 5. Students (need a department)
student_data = [
  [ "Maria", nil, "Santos",    1, "BS Computer Engineering", cpe ],
  [ "Juan",  nil, "Dela Cruz", 2, "BS Computer Engineering", cpe ],
  [ "Ana",   nil, "Reyes",     3, "BS Computer Science",     cs ],
  [ "Luis",  nil, "Garcia",    4, "BS Computer Science",     cs ]
]

students = student_data.map do |first_name, middle_name, last_name, year, program, dept|
  Student.find_or_create_by!(first_name: first_name, middle_name: middle_name, last_name: last_name) do |s|
    s.year_level = year
    s.program = program
    s.department = dept
  end
end

# 6. Classlists (need a student and a section)
students.each do |student|
  [sec_a, sec_b].each do |section|
    Classlist.find_or_create_by!(student: student, section: section)
  end
end

# Generate 40 student records using Faker

departments = Department.all.to_a

if departments.empty?
  raise "No departments found. Create a department first."
end

if Student.count >= 40
  puts "There are already #{Student.count} students in the database."
else
  remaining = 40 - Student.count

  remaining.times do
    units = rand(12..24)

    Student.create!(
      first_name: Faker::Name.first_name,
      middle_name: (rand < 0.4 ? Faker::Name.first_name : nil),
      last_name: Faker::Name.last_name,
      department: departments.sample,
      program: [ "BS Computer Engineering", "BS Information Technology",
                "BS Computer Science", "BS Electronics Engineering" ].sample,
      year_level: rand(1..4),
      number_of_units: units,
      subjects_count: rand(4..8),
      tuition_fee: units * 1000
    )
  end

  puts "Successfully generated #{remaining} student records."
end

# Backfill any existing students that still don't have a login account
Student.where(user_id: nil).find_each do |student|
  StudentAccountGenerator.create_for!(student)
end

# 7. Default User Accounts

admin = User.find_or_initialize_by(email: "admin@myadnu.local")
admin.password = "Admin12345!"
admin.password_confirmation = "Admin12345!"
admin.role = "admin"
admin.save!

staff = User.find_or_initialize_by(email: "staff@myadnu.local")
staff.password = "Staff12345!"
staff.password_confirmation = "Staff12345!"
staff.role = "staff"
staff.save!

puts "Default user accounts created successfully."