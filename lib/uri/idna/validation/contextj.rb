# frozen_string_literal: true

require_relative "../data/codepoint_classes"
require_relative "../data/joining_types"
require_relative "../data/virama_combining_classes"

module URI
  module IDNA
    module Validation
      # https://datatracker.ietf.org/doc/html/rfc5892
      module ContextJ
        class << self
          CONTEXTJ_REGEX = Regexp.new("[#{CODEPOINT_CLASSES['CONTEXTJ']}]").freeze
          VIRAMA_COMBINING_CLASSES_REGEX = Regexp.new(VIRAMA_COMBINING_CLASSES).freeze

          def call(label)
            return if label.ascii_only?

            offset = 0
            while (pos = label.index(CONTEXTJ_REGEX, offset))
              raise InvalidCodepointContextError, error_message(label, pos) unless valid_contextj?(label, pos)

              offset = pos + 1
            end
          end

          private

          def valid_contextj?(label, pos)
            case label[pos]
              # https://datatracker.ietf.org/doc/html/rfc5892#appendix-A.1
            when "\u200c"
              return true if pos > 0 && VIRAMA_COMBINING_CLASSES_REGEX.match?(label[pos - 1])

              return joins?(label, (pos - 1).downto(0), "L".ord) &&
                     joins?(label, (pos + 1).upto(label.length - 1), "R".ord)
              # https://datatracker.ietf.org/doc/html/rfc5892#appendix-A.2
            when "\u200d"
              return VIRAMA_COMBINING_CLASSES_REGEX.match?(label[pos - 1]) if pos > 0
            end
            false
          end

          def joins?(label, positions, joining_type)
            positions.each do |i|
              type = JOINING_TYPES[label[i]]
              next if type == "T".ord

              return type == joining_type || type == "D".ord
            end
            false
          end

          def error_message(label, pos)
            format("ContextJ codepoint U+%04X at position %d of %p not allowed", label[pos].ord, pos + 1, label)
          end
        end
      end
    end
  end
end
