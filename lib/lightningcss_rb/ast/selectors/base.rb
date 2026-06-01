# frozen_string_literal: true

module LightningcssRb
  class AST
    module Selectors
      class Base
        attr_reader :node

        def self.node_attr_reader(*names)
          names.each do |name|
            define_method name do
              node[name]
            end
          end
        end

        def self.from_ast(node)
          new(node: node)
        end

        def initialize(node:)
          @node = node
        end

        def to_css
          raise NotImplementedError, "#{self.class.name} must implement #{to_css}"
        end

        def to_s = to_css
      end
    end
  end
end
