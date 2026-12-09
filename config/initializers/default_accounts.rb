Rails.application.config.after_initialize do
  next if Rails.env.test?
  next if defined?(Rails::Console)

  DefaultAccountsEnsurer.ensure!
end
