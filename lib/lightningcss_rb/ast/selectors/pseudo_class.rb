# frozen_string_literal: true

module LightningcssRb
  class AST
    module Selectors
      class PseudoClass < Base
        node_attr_reader :kind

        def to_css # rubocop:disable Metrics/CyclomaticComplexity, Metrics/MethodLength, Metrics/AbcSize
          case kind
          when "not"    then ":not(#{render_selector_list(node[:selectors])})"
          when "is"     then ":is(#{render_selector_list(node[:selectors])})"
          when "where"  then ":where(#{render_selector_list(node[:selectors])})"
          when "has"    then ":has(#{render_selector_list(node[:selectors])})"
          when "any"    then ":#{vendor_prefix_str(node[:vendorPrefix])}any(#{render_selector_list(node[:selectors])})"
          when "host"   then node[:selectors] ? ":host(#{render_selector(node[:selectors])})" : ":host"
          when "local"  then ":local(#{render_selector(node[:selector])})"
          when "global" then ":global(#{render_selector(node[:selector])})"
          when "lang"   then ":lang(#{node[:languages].join(", ")})"
          when "dir"    then ":dir(#{node[:direction]})"
          when "webkit-scrollbar" then ":#{node[:value]}"
          when "nth-child"        then ":nth-child(#{nth_str}#{of_str})"
          when "nth-last-child"   then ":nth-last-child(#{nth_str}#{of_str})"
          when "nth-of-type"      then ":nth-of-type(#{nth_str})"
          when "nth-last-of-type" then ":nth-last-of-type(#{nth_str})"
          when "nth-col"          then ":nth-col(#{nth_str})"
          when "nth-last-col"     then ":nth-last-col(#{nth_str})"
          when "active-view-transition-type" then ":active-view-transition-type(#{node[:type].join(", ")})"
          when "state"  then ":state(#{node[:state]})"
          when "custom" then ":#{node[:name]}"
          when "custom-function" then ":#{node[:name]}()"
          else ":#{kind}"
          end
        end

        private

        def render_selector_list(selectors)
          selectors.map { |sel| render_selector(sel) }.join(", ")
        end

        def render_selector(components)
          components.map { |h| Selectors.from_ast(h).to_css }.join
        end

        def nth_str
          a = node[:a]
          b = node[:b]
          return b.to_s if a == 0
          return "n" if a == 1 && b == 0
          return "n+#{b}" if a == 1

          s = "#{a}n"
          s += "+#{b}" if b.positive?
          s += b.to_s  if b.negative?
          s
        end

        def of_str
          return "" unless node[:of]

          " of #{render_selector_list(node[:of])}"
        end

        def vendor_prefix_str(prefixes)
          return "" if prefixes.nil? || prefixes.empty?

          "-#{prefixes.first}-"
        end
      end
    end
  end
end
