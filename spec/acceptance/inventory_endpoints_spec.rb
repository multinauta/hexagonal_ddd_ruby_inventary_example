require_relative '../spec_helper'
require_relative '../../lib/inventory/infrastructure/web/api'

RSpec.describe 'Inventory API Endpoint Acceptance Tests', type: :request do
  include Rack::Test::Methods

  def app
    Inventory::Infrastructure::Web::API
  end

  describe 'POST /api/v1/products' do
    it 'creates a new product' do
      payload = {
        sku: 'WIDGET-999',
        name: 'Super Widget',
        description: 'Test Description'
      }.to_json

      post '/api/v1/products', payload, { 'CONTENT_TYPE' => 'application/json' }

      expect(last_response.status).to eq(201)
      response_data = JSON.parse(last_response.body, symbolize_names: true)
      expect(response_data[:sku]).to eq('WIDGET-999')
      expect(response_data[:name]).to eq('Super Widget')
    end

    it 'returns 400 when creating product with duplicate SKU' do
      payload = { sku: 'WIDGET-DUP', name: 'Widget 1' }.to_json
      post '/api/v1/products', payload, { 'CONTENT_TYPE' => 'application/json' }
      expect(last_response.status).to eq(201)

      post '/api/v1/products', payload, { 'CONTENT_TYPE' => 'application/json' }
      expect(last_response.status).to eq(400)
      response_data = JSON.parse(last_response.body, symbolize_names: true)
      expect(response_data[:error]).to include('already exists')
    end
  end

  describe 'GET /api/v1/products/:sku' do
    it 'returns product details when found' do
      create_payload = { sku: 'SKU-READ-01', name: 'Readable Item' }.to_json
      post '/api/v1/products', create_payload, { 'CONTENT_TYPE' => 'application/json' }

      get '/api/v1/products/SKU-READ-01'

      expect(last_response.status).to eq(200)
      data = JSON.parse(last_response.body, symbolize_names: true)
      expect(data[:sku]).to eq('SKU-READ-01')
      expect(data[:name]).to eq('Readable Item')
    end

    it 'returns 404 when product is not found' do
      get '/api/v1/products/NONEXISTENT-SKU'

      expect(last_response.status).to eq(404)
    end
  end

  describe 'POST /api/v1/inventory/add and GET /api/v1/inventory/:sku' do
    before do
      product_payload = { sku: 'SKU-INV-100', name: 'Inventory Product' }.to_json
      post '/api/v1/products', product_payload, { 'CONTENT_TYPE' => 'application/json' }
    end

    it 'adds stock to warehouse location and queries stock level' do
      add_payload = {
        sku: 'SKU-INV-100',
        location_code: 'BOD-SECTION-A',
        quantity: 50
      }.to_json

      post '/api/v1/inventory/add', add_payload, { 'CONTENT_TYPE' => 'application/json' }

      expect(last_response.status).to eq(200)
      data = JSON.parse(last_response.body, symbolize_names: true)
      expect(data[:quantity]).to eq(50)
      expect(data[:location_code]).to eq('BOD-SECTION-A')

      # Query stock level
      get '/api/v1/inventory/SKU-INV-100'
      expect(last_response.status).to eq(200)
      query_data = JSON.parse(last_response.body, symbolize_names: true)
      expect(query_data[:items].first[:quantity]).to eq(50)
    end
  end

  describe 'POST /api/v1/inventory/remove' do
    before do
      post '/api/v1/products', { sku: 'SKU-REM-200', name: 'Removable Product' }.to_json, { 'CONTENT_TYPE' => 'application/json' }
      post '/api/v1/inventory/add', { sku: 'SKU-REM-200', location_code: 'LOC-1', quantity: 30 }.to_json, { 'CONTENT_TYPE' => 'application/json' }
    end

    it 'removes stock successfully' do
      rem_payload = {
        sku: 'SKU-REM-200',
        location_code: 'LOC-1',
        quantity: 10
      }.to_json

      post '/api/v1/inventory/remove', rem_payload, { 'CONTENT_TYPE' => 'application/json' }

      expect(last_response.status).to eq(200)
      data = JSON.parse(last_response.body, symbolize_names: true)
      expect(data[:quantity]).to eq(20)
    end

    it 'returns 400 when trying to remove more stock than available' do
      rem_payload = {
        sku: 'SKU-REM-200',
        location_code: 'LOC-1',
        quantity: 50
      }.to_json

      post '/api/v1/inventory/remove', rem_payload, { 'CONTENT_TYPE' => 'application/json' }

      expect(last_response.status).to eq(400)
      data = JSON.parse(last_response.body, symbolize_names: true)
      expect(data[:error]).to include('Cannot remove 50 items')
    end
  end
end
