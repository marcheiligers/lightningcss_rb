# frozen_string_literal: true

module LightningcssRb
  class AST
    module Selectors
      class Combinator < Base
        node_attr_reader :value

        STRINGS = {
          "descendant" => " ",
          "child" => " > ",
          "next-sibling" => " + ",
          "later-sibling" => " ~ ",
          "pseudo-element" => "",
          "slot-assignment" => "",
          "part" => "",
          "deep-descendant" => " >>> ",
          "deep" => " /deep/ "
        }.freeze

        def to_css = STRINGS.fetch(value, " ")
      end
    end
  end
end
