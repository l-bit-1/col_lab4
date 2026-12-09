class SplitStudentNameAndBackfillStudentAccounts < ActiveRecord::Migration[8.1]
  def up
    add_column :students, :first_name, :string
    add_column :students, :middle_name, :string
    add_column :students, :last_name, :string

    Student.reset_column_information

    Student.find_each do |student|
      if student.first_name.blank? && student.last_name.blank? && student.name.present?
        parts = StudentAccountGenerator.parse_full_name(student.name)
        student.update_columns(
          first_name: parts[:first_name],
          middle_name: parts[:middle_name],
          last_name: parts[:last_name]
        )
      end

      StudentAccountGenerator.create_for!(student) if student.user_id.nil?
    end
  end

  def down
    remove_column :students, :last_name
    remove_column :students, :middle_name
    remove_column :students, :first_name
  end
end
