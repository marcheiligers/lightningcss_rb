# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "lightningcss_rb"

require "minitest/autorun"

class Minitest::Test
  def css_fixture(name)
    File.read(File.expand_path(File.join(__dir__, "fixtures", "#{name}.css")))
  end
end
