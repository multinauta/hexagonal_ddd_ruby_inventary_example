require 'sequel'

module Inventory
  module Infrastructure
    class Database
      class << self
        def connect
          @db ||= begin
            url = ENV['DATABASE_URL'] || default_database_url
            Sequel.connect(url, max_connections: 10)
          end
        end

        def db
          @db || connect
        end

        def disconnect
          @db&.disconnect
          @db = nil
        end

        private

        def default_database_url
          env = ENV.fetch('RACK_ENV', 'development')
          db_name = env == 'test' ? 'inventory_test' : 'inventory'
          "postgres://postgres:passw0rd@localhost:5432/#{db_name}"
        end
      end
    end
  end
end
