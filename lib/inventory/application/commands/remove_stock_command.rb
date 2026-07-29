require_relative '../../../../config/container'

module Inventory
  module Application
    module Commands
      class RemoveStockCommand
        include Import['repositories.inventory_repository']

        def call(sku:, location_code:, quantity:)
          item = inventory_repository.find_by_sku_and_location(sku, location_code)
          raise ArgumentError, "No inventory record found for SKU '#{sku}' at location '#{location_code}'" unless item

          item.remove_stock(quantity)
          inventory_repository.save(item)
        end
      end
    end
  end
end
