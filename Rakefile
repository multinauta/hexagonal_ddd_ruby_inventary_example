require_relative 'config/environment'
require 'sequel/extensions/migration'
require 'rspec/core/rake_task'

RSpec::Core::RakeTask.new(:spec)

namespace :db do
  desc 'Run migrations'
  task :migrate do
    db = Inventory::Infrastructure::Database.db
    migrations_path = File.expand_path('db/migrations', __dir__)
    puts "Running migrations from #{migrations_path} on database #{db.opts[:database]}..."
    Sequel::Migrator.run(db, migrations_path)
    puts 'Migrations completed successfully.'
  end

  desc 'Rollback last migration'
  task :rollback do
    db = Inventory::Infrastructure::Database.db
    migrations_path = File.expand_path('db/migrations', __dir__)
    version = Sequel::Migrator.migrator_class(migrations_path).get_current_migration_version(db)
    target = version > 0 ? version - 1 : 0
    puts "Rolling back database #{db.opts[:database]} to version #{target}..."
    Sequel::Migrator.run(db, migrations_path, target: target)
    puts 'Rollback completed successfully.'
  end
end

task default: :spec
