module Inventory
  module Domain
    module ValueObjects
      class LocationCode
        attr_reader :value

        def initialize(value)
          str_val = value.to_s.strip.upcase
          raise ArgumentError, 'Location code cannot be empty' if str_val.empty?

          @value = str_val.freeze
          freeze
        end

        def ==(other)
          other.is_a?(LocationCode) && value == other.value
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
