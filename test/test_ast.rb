# frozen_string_literal: true

require "test_helper"

class TestAST < Minitest::Test
  def test_selectors
    ast = LightningcssRb::AST.new(css_fixture("index"))
    puts ast.selectors
  rescue LightningcssRb::UnknownError => e
    puts e.pretty_print
  end

  def test_nested_css
    rule = <<~RULE
      a {
        color: var(--color-green);
        text-decoration: none;

        &:hover {
          text-decoration: underline;
        }
      }
    RULE

    ast = LightningcssRb::AST.new(rule)

    assert_equal(%w[a a:hover], ast.selectors)
  end

  def test_universals
    rule = <<~RULE
      *,
      *::before,
      *::after {
        box-sizing: border-box;
        margin: 0;
        padding: 0;
      }
    RULE

    ast = LightningcssRb::AST.new(rule)

    assert_equal(%w[* *::before *::after], ast.selectors)
  end

  def test_aria_attribute
    rule = <<~RULE
      .site-nav a[aria-current="page"] {
        opacity: 1;
        text-decoration: none;
      }
    RULE

    ast = LightningcssRb::AST.new(rule)

    assert_equal(%w[* *::before *::after], ast.selectors)
  rescue LightningcssRb::UnknownError => e
    puts e.pretty_print
  end
end
