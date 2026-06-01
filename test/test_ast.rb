# frozen_string_literal: true

require "test_helper"

class TestAST < Minitest::Test
  def test_selectors
    ast = LightningcssRb::AST.new(css_fixture("index"))
    # puts '-' * 100
    # puts ast.selectors
    # puts '-' * 100
    # puts File.open(File.join(__dir__, 'fixtures', 'index.ast.json'), 'w') { |f| f.puts JSON.pretty_generate(ast.ast) }

    assert_instance_of Array, ast.selectors
    assert(ast.selectors.all? { |s| s.is_a?(String) && !s.empty? })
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

  def test_pseudo_element_canonical_form
    ast = LightningcssRb::AST.new("a:before { color: red; } a::before { color: blue; }")

    assert_equal(["a::before", "a::before"], ast.selectors)
  end

  def test_attribute_presence
    ast = LightningcssRb::AST.new("[disabled] { opacity: 0.5; }")

    assert_equal(["[disabled]"], ast.selectors)
  end

  def test_attribute_equality
    ast = LightningcssRb::AST.new('.site-nav a[aria-current="page"] { opacity: 1; }')

    assert_equal(['.site-nav a[aria-current="page"]'], ast.selectors)
  end

  def test_attribute_operators
    cases = {
      '[foo~="bar"]' => '[foo~="bar"]',
      '[foo|="bar"]' => '[foo|="bar"]',
      '[foo^="bar"]' => '[foo^="bar"]',
      '[foo$="bar"]' => '[foo$="bar"]',
      '[foo*="bar"]' => '[foo*="bar"]'
    }
    cases.each do |css, expected|
      ast = LightningcssRb::AST.new("#{css} { color: red; }")

      assert_equal([expected], ast.selectors, "failed for #{css}")
    end
  end

  def test_attribute_case_insensitive
    ast = LightningcssRb::AST.new('[lang|="en" i] { color: red; }')

    assert_equal(['[lang|="en" i]'], ast.selectors)
  end

  def test_combinators
    ast = LightningcssRb::AST.new("a > b + c ~ d { color: red; }")

    assert_equal(["a > b + c ~ d"], ast.selectors)
  end

  def test_namespace_any
    ast = LightningcssRb::AST.new("*|* { color: red; }")

    assert_equal(["*|*"], ast.selectors)
  end

  def test_pseudo_class_not
    ast = LightningcssRb::AST.new(".site-nav a:hover:not([aria-current='page']):not(.nav-cta) { color: red; }")

    assert_equal(['.site-nav a:hover:not([aria-current="page"]):not(.nav-cta)'], ast.selectors)
  end

  def test_pseudo_class_nth
    ast = LightningcssRb::AST.new(":nth-child(2n+1) { color: red; }")

    assert_equal([":nth-child(2n+1)"], ast.selectors)
  end

  def test_pseudo_class_nth_of
    ast = LightningcssRb::AST.new(":nth-child(2n+1 of li) { color: red; }")

    assert_equal([":nth-child(2n+1 of li)"], ast.selectors)
  end

  def test_pseudo_class_is
    ast = LightningcssRb::AST.new(":is(h1, h2, h3) { color: red; }")

    assert_equal([":is(h1, h2, h3)"], ast.selectors)
  end

  def test_pseudo_class_lang
    ast = LightningcssRb::AST.new(":lang(en, fr) { color: red; }")

    assert_equal([":lang(en, fr)"], ast.selectors)
  end

  def test_pseudo_class_first_child
    ast = LightningcssRb::AST.new(":first-child { color: red; }")

    assert_equal([":first-child"], ast.selectors)
  end

  def test_id_and_class
    ast = LightningcssRb::AST.new("#main .content { color: red; }")

    assert_equal(["#main .content"], ast.selectors)
  end
end
