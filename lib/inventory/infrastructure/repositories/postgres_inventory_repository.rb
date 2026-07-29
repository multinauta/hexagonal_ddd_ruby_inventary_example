require_relative '../../../../config/database'
require_relative '../../domain/ports/inventory_repository_port'
require_relative '../../domain/entities/inventory_item'

module Inventory
  module Infrastructure
    module Repositories
      class PostgresInventoryRepository < Domain::Ports::InventoryRepositoryPort
        def db
          Database.db
        end

        def dataset
          db[:inventory_items]
        end

        def save(inventory_item)
          sku_str = inventory_item.sku.to_s
          loc_str = inventory_item.location_code.to_s

          row = dataset.where(sku: sku_str, location_code: loc_str).first

          if row
            dataset.where(id: row[:id]).update(
              quantity: inventory_item.quantity.value,
              reserved_quantity: inventory_item.reserved_quantity.value,
              updated_at: Time.now
            )
            find_by_sku_and_location(sku_str, loc_str)
          else
            id = dataset.insert(
              sku: sku_str,
              location_code: loc_str,
              quantity: inventory_item.quantity.value,
              reserved_quantity: inventory_item.reserved_quantity.value,
              created_at: Time.now,
              updated_at: Time.now
            )
            Domain::Entities::InventoryItem.new(
              id: id,
              sku: sku_str,
              location_code: loc_str,
              quantity: inventory_item.quantity.value,
              reserved_quantity: inventory_item.reserved_quantity.value
            )
          end
        end

        def find_by_sku_and_location(sku, location_code)
          sku_str = sku.to_s.strip.upcase
          loc_str = location_code.to_s.strip.upcase
          row = dataset.where(sku: sku_str, location_code: loc_str).first
          return nil unless row

          map_to_entity(row)
        end

        def find_by_sku(sku)
          sku_str = sku.to_s.strip.upcase
          dataset.where(sku: sku_str).map { |row| map_to_entity(row) }
        end

        private

        def map_to_entity(row)
          Domain::Entities::InventoryItem.new(
            id: row[:id],
            sku: row[:sku],
            location_code: row[:location_code],
            quantity: row[:quantity],
            reserved_quantity: row[:reserved_quantity]
          )
        end
      end
    end
  end
end
