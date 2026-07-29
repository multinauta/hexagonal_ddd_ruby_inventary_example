require_relative '../../../../config/container'
require_relative '../../domain/entities/inventory_item'

module Inventory
  module Application
    module Commands
      class AddStockCommand
        include Import[
          'repositories.product_repository',
          'repositories.inventory_repository'
        ]

        def call(sku:, location_code:, quantity:)
          product = product_repository.find_by_sku(sku)
          raise ArgumentError, "Product with SKU '#{sku}' does not exist" unless product

          item = inventory_repository.find_by_sku_and_location(sku, location_code)
          if item.nil?
            item = Domain::Entities::InventoryItem.new(
              sku: sku,
              location_code: location_code,
              quantity: 0
            )
          end

          item.add_stock(quantity)
          inventory_repository.save(item)
        end
      end
    end
  end
end
