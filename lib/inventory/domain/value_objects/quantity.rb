module Inventory
  module Domain
    module ValueObjects
      class Quantity
        attr_reader :value

        def initialize(value)
          int_val = Integer(value)
          raise ArgumentError, 'Quantity cannot be negative' if int_val < 0

          @value = int_val
          freeze
        rescue ArgumentError => e
          raise ArgumentError, "Invalid quantity: #{e.message}"
        end

        def add(amount)
          amt = amount.is_a?(Quantity) ? amount.value : Integer(amount)
          Quantity.new(value + amt)
        end

        def subtract(amount)
          amt = amount.is_a?(Quantity) ? amount.value : Integer(amount)
          raise ArgumentError, 'Insufficient quantity for subtraction' if value < amt

          Quantity.new(value - amt)
        end

        def ==(other)
          other.is_a?(Quantity) && value == other.value
        end
        alias_method :eql?, :==

        def hash
          value.hash
        end

        def to_s
          value.to_s
        end
      end
    end
  end
end
