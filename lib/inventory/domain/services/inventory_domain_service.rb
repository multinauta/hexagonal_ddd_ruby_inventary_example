module Inventory
  module Domain
    module Services
      class InventoryDomainService
        # Transfers stock from source inventory item to target inventory item
        def transfer_stock(source_item:, target_item:, quantity:)
          source_item.remove_stock(quantity)
          target_item.add_stock(quantity)
          { source: source_item, target: target_item }
        end

        # Sums total quantity from an array of InventoryItems
        def calculate_total_stock(items)
          items.sum { |item| item.quantity.value }
        end
      end
    end
  end
end
