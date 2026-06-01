# frozen_string_literal: true

module LightningcssRb
  class AST
    module Selectors
      class ClassSelector < Base
        node_attr_reader :name

        def to_css = ".#{name}"
      end
    end
  end
end
