require_relative '../value_objects/sku'
require_relative '../value_objects/quantity'
require_relative '../value_objects/location_code'

module Inventory
  module Domain
    module Entities
      class InventoryItem
        attr_reader :id, :sku, :location_code, :quantity, :reserved_quantity

        def initialize(id: nil, sku:, location_code:, quantity: 0, reserved_quantity: 0)
          @id = id
          @sku = sku.is_a?(ValueObjects::SKU) ? sku : ValueObjects::SKU.new(sku)
          @location_code = location_code.is_a?(ValueObjects::LocationCode) ? location_code : ValueObjects::LocationCode.new(location_code)
          @quantity = quantity.is_a?(ValueObjects::Quantity) ? quantity : ValueObjects::Quantity.new(quantity)
          @reserved_quantity = reserved_quantity.is_a?(ValueObjects::Quantity) ? reserved_quantity : ValueObjects::Quantity.new(reserved_quantity)
        end

        def add_stock(amount)
          qty_to_add = amount.is_a?(ValueObjects::Quantity) ? amount : ValueObjects::Quantity.new(amount)
          @quantity = @quantity.add(qty_to_add)
          self
        end

        def remove_stock(amount)
          qty_to_remove = amount.is_a?(ValueObjects::Quantity) ? amount : ValueObjects::Quantity.new(amount)
          if available_quantity.value < qty_to_remove.value
            raise ArgumentError, "Cannot remove #{qty_to_remove.value} items. Only #{available_quantity.value} available."
          end

          @quantity = @quantity.subtract(qty_to_remove)
          self
        end

        def available_quantity
          @quantity.subtract(@reserved_quantity)
        end

        def to_h
          {
            id: id,
            sku: sku.to_s,
            location_code: location_code.to_s,
            quantity: quantity.value,
            reserved_quantity: reserved_quantity.value,
            available_quantity: available_quantity.value
          }
        end
      end
    end
  end
end
