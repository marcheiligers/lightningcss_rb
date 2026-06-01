# frozen_string_literal: true

module LightningcssRb
  class AST
    module Selectors
      class Nesting < Base
        def to_css = "&"
      end
    end
  end
end
