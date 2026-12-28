# frozen_string_literal: true

require "test/unit"
require "tintype/source"

class SourceTest < Test::Unit::TestCase
  def test_binary_input_and_line_endings
    input = "a\xff\r\nb\rc\n\n".b.freeze
    assert_equal "a\uFFFD\nb\nc\n", Tintype::Source.normalize(input, 8)
    assert_equal "日本", Tintype::Source.normalize("日本".b, 8)
  end

  def test_ansi_and_xml_controls
    input = "\e[31mred\e[0m\0\x7f\u009b32m\uFFFF\uFFFE\e]0;title\a\e]8;;https://example.org\e\\link\e]8;;\e\\"
    assert_equal "redlink", Tintype::Source.normalize(input, 8)
  end

  def test_tab_stops_follow_visible_columns_and_reset_each_line
    assert_equal "あ  x   y\n    z", Tintype::Source.normalize("\e[1mあ\tx\ty\n\tz", 4)
    assert_equal "    ", Tintype::Source.normalize("\t\t", 2)
    assert_raise(ArgumentError) { Tintype::Source.normalize("x", 0) }
  end
end
