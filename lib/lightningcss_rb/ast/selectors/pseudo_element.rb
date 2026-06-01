# frozen_string_literal: true

module LightningcssRb
  class AST
    module Selectors
      class PseudoElement < Base
        node_attr_reader :kind

        SIMPLE = %w[
          after before first-line first-letter details-content target-text
          search-text marker cue cue-region view-transition picker-icon
          checkmark grammar-error spelling-error
        ].freeze

        VENDOR_PREFIXED = %w[selection placeholder backdrop file-selector-button].freeze

        def to_css # rubocop:disable Metrics/CyclomaticComplexity, Metrics/MethodLength, Metrics/AbcSize
          if SIMPLE.include?(kind)
            "::#{kind}"
          elsif VENDOR_PREFIXED.include?(kind)
            "::#{vendor_prefix_str(node[:vendorPrefix])}#{kind}"
          else
            case kind
            when "highlight-function"  then "::highlight(#{node[:name]})"
            when "cue-function"        then "::cue(#{render_selector(node[:selector])})"
            when "cue-region-function" then "::cue-region(#{render_selector(node[:selector])})"
            when "picker-function"     then "::picker(#{node[:identifier]})"
            when "slotted"             then "::slotted(#{render_selector(node[:selector])})"
            when "part"                then "::part(#{node[:names].join(" ")})"
            when "custom"              then "::#{node[:name]}"
            when "custom-function"     then "::#{node[:name]}()"
            when "view-transition-group", "view-transition-image-pair",
                 "view-transition-old", "view-transition-new"
              "::#{kind}(#{view_transition_part(node[:part])})"
            when "webkit-scrollbar"
              "::-webkit-scrollbar#{webkit_scrollbar_suffix(node[:value])}"
            else
              "::#{kind}"
            end
          end
        end

        def to_s = to_css

        private

        def render_selector(components)
          components.map { |h| Selectors.from_ast(h).to_css }.join
        end

        def vendor_prefix_str(prefixes)
          return "" if prefixes.nil? || prefixes.empty?

          "-#{prefixes.first}-"
        end

        def view_transition_part(part)
          part[:name] || "*"
        end

        def webkit_scrollbar_suffix(value)
          value == "scrollbar" ? "" : "-#{value}"
        end
      end
    end
  end
end
