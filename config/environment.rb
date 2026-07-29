ENV['RACK_ENV'] ||= 'development'

require 'bundler/setup'
Bundler.require(:default, ENV['RACK_ENV'].to_sym)

$LOAD_PATH.unshift(File.expand_path('../lib', __dir__))

require_relative 'database'
require_relative 'container'

# Connect to Database
Inventory::Infrastructure::Database.connect
