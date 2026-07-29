require_relative '../spec_helper'
require_relative '../../lib/inventory/application/commands/create_product_command'
require_relative '../../lib/inventory/application/commands/add_stock_command'
require_relative '../../lib/inventory/application/commands/remove_stock_command'
require_relative '../../lib/inventory/application/queries/get_product_query'
require_relative '../../lib/inventory/application/queries/get_stock_level_query'

RSpec.describe 'Application Layer Commands and Queries (CQRS)' do
  let(:create_product_cmd) { Inventory::Application::Commands::CreateProductCommand.new }
  let(:add_stock_cmd) { Inventory::Application::Commands::AddStockCommand.new }
  let(:remove_stock_cmd) { Inventory::Application::Commands::RemoveStockCommand.new }
  let(:get_product_query) { Inventory::Application::Queries::GetProductQuery.new }
  let(:get_stock_query) { Inventory::Application::Queries::GetStockLevelQuery.new }

  describe 'Product & Stock Workflow' do
    it 'creates product, adds stock, queries stock, and removes stock' do
      # 1. Create Product
      product = create_product_cmd.call(
        sku: 'LAPTOP-PRO-15',
        name: 'MacBook Pro 15',
        description: 'High performance laptop'
      )
      expect(product.sku.to_s).to eq('LAPTOP-PRO-15')

      # 2. Query Product
      product_data = get_product_query.call('LAPTOP-PRO-15')
      expect(product_data[:name]).to eq('MacBook Pro 15')

      # 3. Add Stock
      stock_item = add_stock_cmd.call(
        sku: 'LAPTOP-PRO-15',
        location_code: 'SHELF-A1',
        quantity: 15
      )
      expect(stock_item.quantity.value).to eq(15)

      # 4. Query Stock Level
      levels = get_stock_query.call(sku: 'LAPTOP-PRO-15', location_code: 'SHELF-A1')
      expect(levels.first[:quantity]).to eq(15)

      # 5. Remove Stock
      updated_item = remove_stock_cmd.call(
        sku: 'LAPTOP-PRO-15',
        location_code: 'SHELF-A1',
        quantity: 5
      )
      expect(updated_item.quantity.value).to eq(10)
    end
  end
end
