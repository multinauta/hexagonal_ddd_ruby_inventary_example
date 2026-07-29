module Inventory
  module Domain
    module ValueObjects
      class SKU
        attr_reader :value

        def initialize(value)
          str_val = value.to_s.strip.upcase
          raise ArgumentError, 'SKU cannot be empty' if str_val.empty?
          raise ArgumentError, "Invalid SKU format: #{value}" unless str_val.match?(/\A[A-Z0-9\-_]{3,30}\z/)

          @value = str_val.freeze
          freeze
        end

        def ==(other)
          other.is_a?(SKU) && value == other.value
        end
        alias_method :eql?, :==

        def hash
          value.hash
        end

        def to_s
          value
        end
      end
    end
  end
end
