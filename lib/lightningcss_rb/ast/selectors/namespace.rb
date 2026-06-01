# frozen_string_literal: true

module LightningcssRb
  class AST
    module Selectors
      UnknownNamespaceKind = Class.new(UnknownError)

      class Namespace < Base
        node_attr_reader :kind, :prefix

        def to_css
          case kind
          when "none"  then "|"
          when "any"   then "*|"
          when "named" then "#{prefix}|"
          else raise UnknownNamespaceKind(kind, node)
          end
        end
      end
    end
  end
end
