# frozen_string_literal: true

require "test_helper"

class TestLightningcssRb < Minitest::Test
  def test_that_it_has_a_version_number
    refute_nil ::LightningcssRb::VERSION
  end

  def test_parse_returns_ast_hash
    ast = LightningcssRb.parse(".foo { color: red; }")

    assert_kind_of Hash, ast
    assert_equal %i[rules sources sourceMapUrls licenseComments], ast.keys
    assert_equal "style", ast[:rules][0][:type]
  end

  def test_parse_raises_on_invalid_ast_serialization
    assert_raises(LightningcssRb::Error) do
      LightningcssRb.to_css("{ not valid ast }")
    end
  end

  def test_to_css_roundtrips_an_ast
    ast = LightningcssRb.parse(".foo { color: #ff0000; }")

    assert_equal ".foo {\n  color: red;\n}\n", LightningcssRb.to_css(ast)
  end

  def test_to_css_accepts_raw_json
    json = LightningcssRb._parse(".foo { color: #ff0000; }")

    assert_equal ".foo {\n  color: red;\n}\n", LightningcssRb.to_css(json)
  end

  def test_to_css_can_minify
    ast = LightningcssRb.parse(".foo { color: #ff0000; }")

    assert_equal ".foo{color:red}", LightningcssRb.to_css(ast, minify: true)
  end

  def test_transform_optimizes_without_minifying_whitespace
    css = ".foo { margin: 10px 10px 10px 10px; }"

    assert_equal ".foo {\n  margin: 10px;\n}\n", LightningcssRb.transform(css, minify: false)
  end

  def test_minify_removes_whitespace
    css = ".foo { color: #ffffff; margin: 10px 10px 10px 10px; }"

    assert_equal ".foo{color:#fff;margin:10px}", LightningcssRb.minify(css)
  end

  def test_roundtrips_a_non_trivial_stylesheet
    css = <<~CSS
      @media (min-width: 600px) {
        .a, .b > .c {
          background: url("bg.png") no-repeat;
          margin: 1px 2px 1px 2px;
        }
      }
    CSS

    out = LightningcssRb.to_css(LightningcssRb.parse(css), minify: true)

    assert_equal "@media (width>=600px){.a,.b>.c{background:url(bg.png) no-repeat;margin:1px 2px}}", out
  end

  def test_ast_can_be_modified_then_printed
    ast = LightningcssRb.parse(".foo { color: red; }")
    style_rule = ast[:rules][0][:value]
    style_rule[:selectors][0][0][:name] = "bar"

    assert_equal ".bar{color:red}", LightningcssRb.to_css(ast, minify: true)
  end
end
