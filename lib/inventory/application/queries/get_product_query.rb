require_relative '../../../../config/container'

module Inventory
  module Application
    module Queries
      class GetProductQuery
        include Import['repositories.product_repository']

        def call(sku)
          product = product_repository.find_by_sku(sku)
          return nil unless product

          product.to_h
        end
      end
    end
  end
end
