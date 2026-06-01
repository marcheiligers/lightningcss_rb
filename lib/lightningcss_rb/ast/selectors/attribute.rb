# frozen_string_literal: true

module LightningcssRb
  class AST
    module Selectors
      class Attribute < Base
        node_attr_reader :name, :namespace, :operation

        OPERATORS = {
          "equal" => "=",
          "includes" => "~=",
          "dash-match" => "|=",
          "prefix" => "^=",
          "substring" => "*=",
          "suffix" => "$="
        }.freeze

        def to_css # rubocop:disable Metrics/MethodLength
          ns = namespace_prefix
          s = "[#{ns}#{name}"
          if operation
            op  = OPERATORS[operation[:operator]]
            val = operation[:value]
            s += "#{op}\"#{val}\""
            case operation[:caseSensitivity]
            when "ascii-case-insensitive" then s += " i"
            when "explicit-case-sensitive" then s += " s"
            end
          end
          "#{s}]"
        end

        private

        def namespace_prefix
          return "" if namespace.nil?

          case namespace[:type]
          when "any"      then "*|"
          when "specific" then "#{namespace[:prefix]}|"
          else                 ""
          end
        end
      end
    end
  end
end
