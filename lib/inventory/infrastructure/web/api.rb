require 'sinatra/base'
require 'json'
require_relative '../../application/commands/create_product_command'
require_relative '../../application/commands/add_stock_command'
require_relative '../../application/commands/remove_stock_command'
require_relative '../../application/queries/get_product_query'
require_relative '../../application/queries/get_stock_level_query'

module Inventory
  module Infrastructure
    module Web
      class API < Sinatra::Base
        configure do
          set :show_exceptions, false
          set :raise_errors, false
        end

        before do
          content_type :json
        end

        helpers do
          def parse_json_body
            request.body.rewind
            body_text = request.body.read
            return {} if body_text.strip.empty?

            JSON.parse(body_text, symbolize_names: true)
          rescue JSON::ParserError
            halt 400, { error: 'Invalid JSON payload' }.to_json
          end
        end

        # POST /api/v1/products
        post '/api/v1/products' do
          payload = parse_json_body
          command = Application::Commands::CreateProductCommand.new
          product = command.call(
            sku: payload[:sku],
            name: payload[:name],
            description: payload[:description]
          )

          status 201
          product.to_h.to_json
        rescue ArgumentError => e
          status 400
          { error: e.message }.to_json
        end

        # GET /api/v1/products/:sku
        get '/api/v1/products/:sku' do
          query = Application::Queries::GetProductQuery.new
          result = query.call(params[:sku])

          if result
            status 200
            result.to_json
          else
            status 404
            { error: "Product with SKU '#{params[:sku]}' not found" }.to_json
          end
        end

        # POST /api/v1/inventory/add
        post '/api/v1/inventory/add' do
          payload = parse_json_body
          command = Application::Commands::AddStockCommand.new
          item = command.call(
            sku: payload[:sku],
            location_code: payload[:location_code],
            quantity: payload[:quantity]
          )

          status 200
          item.to_h.to_json
        rescue ArgumentError => e
          status 400
          { error: e.message }.to_json
        end

        # POST /api/v1/inventory/remove
        post '/api/v1/inventory/remove' do
          payload = parse_json_body
          command = Application::Commands::RemoveStockCommand.new
          item = command.call(
            sku: payload[:sku],
            location_code: payload[:location_code],
            quantity: payload[:quantity]
          )

          status 200
          item.to_h.to_json
        rescue ArgumentError => e
          status 400
          { error: e.message }.to_json
        end

        # GET /api/v1/inventory/:sku
        get '/api/v1/inventory/:sku' do
          query = Application::Queries::GetStockLevelQuery.new
          location = params[:location_code]
          results = query.call(sku: params[:sku], location_code: location)

          if results.nil? || results.empty?
            status 404
            { error: "No inventory record found for SKU '#{params[:sku]}'" }.to_json
          else
            status 200
            { sku: params[:sku], items: results }.to_json
          end
        end

        # Error handler
        error do
          env['sinatra.error'].message.to_json
        end
      end
    end
  end
end
