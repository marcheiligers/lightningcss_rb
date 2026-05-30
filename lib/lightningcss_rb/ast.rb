# frozen_string_literal: true

module LightningcssRb
  class AST
    UnknownSelectorType = Class.new(UnknownError)
    UnknownCombinatorType = Class.new(UnknownError)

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
      rules.select { it[:type] == "style" }.flat_map do |rule|
        resolved = resolve_nesting(rule[:value][:selectors], parents)
        resolved.map { |selector| selector_to_s(selector, rule) } +
          collect_selectors(rule[:value][:rules] || [], resolved)
      end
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

    # Build a selector string from its AST parts. Unlike round-tripping through
    # LightningCSS, this preserves the canonical form (e.g. a redundant `*` before
    # a pseudo-element, and `::before` rather than the legacy `:before`).
    def selector_to_s(selector, rule)
      selector.map { |part| part_to_s(part, rule) }.join
    end

    def part_to_s(part, rule) # rubocop:disable Metrics/CyclomaticComplexity, Metrics/MethodLength
      case part[:type]
      when "universal"      then "*"
      when "nesting"        then "&"
      when "type"           then part[:name]
      when "class"          then ".#{part[:name]}"
      when "id"             then "##{part[:name]}"
      when "pseudo-element" then "::#{part[:kind]}"
      when "pseudo-class"   then pseudo_class_to_s(part, rule)
      when "combinator"     then combinator_to_s(part[:value], rule)
      else raise UnknownSelectorType.new("Selector part is unknown: #{part.inspect}", rule)
      end
    end

    def pseudo_class_to_s(part, rule)
      # Functional pseudo-classes (e.g. :nth-child, :not) carry extra keys; render
      # only the bare form for now and surface the rest so they can be added.
      raise UnknownSelectorType.new("Unsupported pseudo-class: #{part.inspect}", rule) unless (part.keys - %i[type kind]).empty?

      ":#{part[:kind]}"
    end

    def combinator_to_s(value, rule)
      case value
      when "descendant"    then " "
      when "child"         then " > "
      when "next-sibling"  then " + "
      when "later-sibling" then " ~ "
      else raise UnknownCombinatorType.new("Combinator is unknown: #{value.inspect}", rule)
      end
    end
  end
end
