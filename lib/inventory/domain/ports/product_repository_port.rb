module Inventory
  module Domain
    module Ports
      class ProductRepositoryPort
        def save(product)
          raise NotImplementedError, "#{self.class} must implement #save"
        end

        def find_by_sku(sku)
          raise NotImplementedError, "#{self.class} must implement #find_by_sku"
        end

        def all
          raise NotImplementedError, "#{self.class} must implement #all"
        end
      end
    end
  end
end
