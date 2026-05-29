# frozen_string_literal: true

require "json"
require_relative "lightningcss_rb/version"
require "lightningcss_rb/lightningcss_rb"

# Ruby bindings for the LightningCSS parser, transformer, and minifier.
#
# The native extension exposes the underlying LightningCSS AST as JSON; the
# methods here wrap those primitives with a friendlier Ruby interface.
module LightningcssRb
  # Raised when LightningCSS fails to parse or serialize. The class itself is
  # defined in the native extension; it is documented here for reference.
  # class Error < StandardError; end

  module_function

  # Parse CSS into the LightningCSS AST as a Ruby Hash (with symbol keys).
  #
  # @param css [String] the CSS source to parse
  # @return [Hash] the parsed stylesheet AST
  # @raise [LightningcssRb::Error] if the CSS cannot be parsed
  def parse(css)
    JSON.parse(_parse(css), symbolize_names: true)
  end

  # Serialize an AST (as returned by {parse}) back to CSS.
  #
  # @param ast [Hash, String] an AST Hash from {parse}, or a raw AST JSON String
  # @param minify [Boolean] remove whitespace and shorten the output
  # @return [String] the serialized CSS
  # @raise [LightningcssRb::Error] if the AST cannot be serialized
  def to_css(ast, minify: false)
    json = ast.is_a?(String) ? ast : JSON.generate(ast)
    _to_css(json, minify)
  end

  # Parse, optimize, and re-print CSS in one step.
  #
  # @param css [String] the CSS source
  # @param minify [Boolean] remove whitespace and shorten the output
  # @return [String] the transformed CSS
  # @raise [LightningcssRb::Error] if the CSS cannot be processed
  def transform(css, minify: true)
    _transform(css, minify)
  end

  # Parse, optimize, and minify CSS. Shorthand for `transform(css, minify: true)`.
  #
  # @param css [String] the CSS source
  # @return [String] the minified CSS
  # @raise [LightningcssRb::Error] if the CSS cannot be processed
  def minify(css)
    _transform(css, true)
  end
end
