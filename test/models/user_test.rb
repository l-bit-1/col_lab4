require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "DefaultAccountsEnsurer creates default admin, staff, and linked student accounts idempotently" do
    DefaultAccountsEnsurer.ensure!

    admin = User.find_by(email: "admin@myadnu.local")
    staff = User.find_by(email: "staff@myadnu.local")
    student_user = User.find_by(email: "student@myadnu.local")

    assert admin&.admin?
    assert admin.authenticate("Admin12345!")

    assert staff&.staff?
    assert staff.authenticate("Staff12345!")

    assert student_user&.student?
    assert student_user.authenticate("Student12345!")
    assert_not_nil student_user.student

    assert_no_difference [ "User.count", "Student.count" ] do
      DefaultAccountsEnsurer.ensure!
    end
  end
end
