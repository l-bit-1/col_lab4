class EnsureDefaultAccounts < ActiveRecord::Migration[8.1]
  def up
    DefaultAccountsEnsurer.ensure!
  end

  def down
    # Leave default accounts intact on rollback to avoid locking users out.
  end
end
