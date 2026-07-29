module Inventory
  module Domain
    module Ports
      class InventoryRepositoryPort
        def save(inventory_item)
          raise NotImplementedError, "#{self.class} must implement #save"
        end

        def find_by_sku_and_location(sku, location_code)
          raise NotImplementedError, "#{self.class} must implement #find_by_sku_and_location"
        end

        def find_by_sku(sku)
          raise NotImplementedError, "#{self.class} must implement #find_by_sku"
        end
      end
    end
  end
end
