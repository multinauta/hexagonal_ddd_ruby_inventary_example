require_relative '../../../../config/container'
require_relative '../../domain/entities/product'

module Inventory
  module Application
    module Commands
      class CreateProductCommand
        include Import['repositories.product_repository']

        def call(sku:, name:, description: nil)
          existing = product_repository.find_by_sku(sku)
          raise ArgumentError, "Product with SKU '#{sku}' already exists" if existing

          product = Domain::Entities::Product.new(
            sku: sku,
            name: name,
            description: description
          )

          product_repository.save(product)
        end
      end
    end
  end
end
