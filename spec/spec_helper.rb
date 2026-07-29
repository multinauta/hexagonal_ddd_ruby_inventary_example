ENV['RACK_ENV'] = 'test'

require_relative '../config/environment'
require 'rack/test'

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.around(:each) do |example|
    db = Inventory::Infrastructure::Database.db
    db.transaction(rollback: :always, auto_savepoint: true) do
      example.run
    end
  end
end
