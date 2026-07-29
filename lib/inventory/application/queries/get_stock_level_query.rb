require_relative '../../../../config/container'

module Inventory
  module Application
    module Queries
      class GetStockLevelQuery
        include Import['repositories.inventory_repository']

        def call(sku:, location_code: nil)
          if location_code
            item = inventory_repository.find_by_sku_and_location(sku, location_code)
            return nil unless item

            [item.to_h]
          else
            items = inventory_repository.find_by_sku(sku)
            items.map(&:to_h)
          end
        end
      end
    end
  end
end
