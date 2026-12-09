require "test_helper"

class StudentTest < ActiveSupport::TestCase
  test "auto-generates student login for simple two-word name" do
    student = Student.create!(
      first_name: "Coco",
      last_name: "Martin",
      year_level: 1,
      program: "BS Computer Science",
      department: departments(:one)
    )

    assert_equal "Coco Martin", student.name
    assert_not_nil student.user
    assert student.user.student?
    assert_equal "cmartin@myadnu.local", student.user.email
    assert student.user.authenticate(StudentAccountGenerator::DEFAULT_PASSWORD)
  end

  test "excludes middle name initial from generated email" do
    student = Student.create!(
      first_name: "Dwayne",
      middle_name: "Rock",
      last_name: "Johnson",
      year_level: 2,
      program: "BS Computer Engineering",
      department: departments(:one)
    )

    assert_equal "Dwayne Rock Johnson", student.name
    assert_equal "djohnson@myadnu.local", student.user.email
  end

  test "joins compound last names cleanly in generated email" do
    student = Student.create!(
      first_name: "Juan",
      last_name: "Dela Cruz",
      year_level: 3,
      program: "BS Computer Science",
      department: departments(:one)
    )

    assert_equal "Juan Dela Cruz", student.name
    assert_equal "jdelacruz@myadnu.local", student.user.email
  end

  test "handles duplicate generated emails by appending a number" do
    first = Student.create!(
      first_name: "Coco",
      last_name: "Martin",
      year_level: 1,
      program: "BS Computer Science",
      department: departments(:one)
    )
    second = Student.create!(
      first_name: "Carlos",
      last_name: "Martin",
      year_level: 1,
      program: "BS Computer Science",
      department: departments(:one)
    )

    assert_equal "cmartin@myadnu.local", first.user.email
    assert_equal "cmartin2@myadnu.local", second.user.email
  end

  test "parse_full_name strips prefixes, suffixes, and keeps surname particles" do
    assert_equal(
      { first_name: "Juan", middle_name: nil, last_name: "Dela Cruz" },
      StudentAccountGenerator.parse_full_name("Juan Dela Cruz")
    )
    assert_equal(
      { first_name: "Maria", middle_name: nil, last_name: "De Los Santos" },
      StudentAccountGenerator.parse_full_name("Maria De Los Santos")
    )
    assert_equal(
      { first_name: "John", middle_name: nil, last_name: "Smith" },
      StudentAccountGenerator.parse_full_name("Dr. John Smith Jr.")
    )
    assert_equal(
      { first_name: "Alton", middle_name: nil, last_name: "Nolan" },
      StudentAccountGenerator.parse_full_name("Amb. Alton Nolan")
    )
  end

  test "destroying a student also removes their linked student user account" do
    student = Student.create!(
      first_name: "Coco",
      last_name: "Martin",
      year_level: 1,
      program: "BS Computer Science",
      department: departments(:one)
    )
    user_id = student.user.id

    student.destroy!
    assert_nil User.find_by(id: user_id)
  end
end
