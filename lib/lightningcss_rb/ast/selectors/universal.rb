# frozen_string_literal: true

module LightningcssRb
  class AST
    module Selectors
      class Universal < Base
        def to_css = "*"
      end
    end
  end
end
