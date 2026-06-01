# frozen_string_literal: true

require_relative "ast/selectors"

module LightningcssRb
  class AST
    UnknownSelectorType = Class.new(UnknownError)

    attr_reader :ast

    def initialize(ast)
      @ast = ast.is_a?(String) ? LightningcssRb.parse(ast) : ast
    end

    def rules
      ast[:rules]
    end

    def selectors
      collect_selectors(rules)
    end

    private

    # Recursively collect fully-resolved selector strings, descending into nested
    # rules and expanding each `&` (nesting) token against the parent selector(s).
    def collect_selectors(rules, parents = nil)
      rules.flat_map do |rule|
        case rule[:type]
        when "style"
          resolved = resolve_nesting(rule.dig(:value, :selectors), parents)
          resolved.map { |selector| selector_to_s(selector) } +
            collect_selectors(rule.dig(:value, :rules), resolved)
        when "media"
          collect_selectors(rule.dig(:value, :rules), parents)
        end
      end.compact
    end

    # Replace the `nesting` token in each selector with each parent selector,
    # producing the cartesian product when a parent has multiple selectors.
    def resolve_nesting(selectors, parents)
      return selectors if parents.nil?

      selectors.flat_map do |selector|
        parents.map do |parent|
          selector.flat_map { |part| part[:type] == "nesting" ? parent : [part] }
        end
      end
    end

    def selector_to_s(selector)
      selector.map { |part| Selectors.from_ast(part).to_css }.join
    end
  end
end
