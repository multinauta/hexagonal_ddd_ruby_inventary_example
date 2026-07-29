require_relative '../value_objects/sku'

module Inventory
  module Domain
    module Entities
      class Product
        attr_reader :id, :sku, :name, :description, :created_at

        def initialize(id: nil, sku:, name:, description: nil, created_at: Time.now)
          @id = id
          @sku = sku.is_a?(ValueObjects::SKU) ? sku : ValueObjects::SKU.new(sku)
          @name = validate_name(name)
          @description = description
          @created_at = created_at
        end

        def to_h
          {
            id: id,
            sku: sku.to_s,
            name: name,
            description: description,
            created_at: created_at
          }
        end

        private

        def validate_name(name_str)
          str = name_str.to_s.strip
          raise ArgumentError, 'Product name cannot be empty' if str.empty?

          str
        end
      end
    end
  end
end
