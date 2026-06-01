# frozen_string_literal: true

require_relative "selectors/base"
require_relative "selectors/combinator"
require_relative "selectors/universal"
require_relative "selectors/namespace"
require_relative "selectors/type_selector"
require_relative "selectors/id"
require_relative "selectors/class_selector"
require_relative "selectors/attribute"
require_relative "selectors/pseudo_class"
require_relative "selectors/pseudo_element"
require_relative "selectors/nesting"

module LightningcssRb
  class AST
    module Selectors
      TYPE_MAP = {
        "combinator" => Combinator,
        "universal" => Universal,
        "namespace" => Namespace,
        "type" => TypeSelector,
        "id" => Id,
        "class" => ClassSelector,
        "attribute" => Attribute,
        "pseudo-class" => PseudoClass,
        "pseudo-element" => PseudoElement,
        "nesting" => Nesting
      }.freeze

      def self.from_ast(node)
        klass = TYPE_MAP[node[:type]]
        raise UnknownSelectorType.new("Unknown selector type: #{node[:type].inspect}", node) unless klass

        klass.from_ast(node)
      end
    end
  end
end
