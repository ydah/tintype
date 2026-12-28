# frozen_string_literal: true

require "test/unit"
require "rexml/document"
require "tintype/source"
require "tintype/theme"
require "tintype/svg"

class SVGTest < Test::Unit::TestCase
  def setup
    @theme = Tintype::Theme.new(:sample) do
      canvas background: "#fff", foreground: "#111", muted: "#888", highlight: "#ffd"
      style :keyword, "#123", bold: true
      style :comment, "#456", italic: true, underline: true
    end
  end

  def test_preserves_text_and_indentation_across_multiline_tokens
    source = "  if if\n\n/* Done ✓\n  <&> */\n((脚注)) [:contents] id:hatenablog"
    tokens = [:text, 2, :keyword, 4, :text, 5, :branch, 7, :comment, source.b.index(" */") + 3, :text, source.bytesize]
    svg = Tintype::SVG.render(source, tokens, { branch: :keyword }, @theme)
    assert_not_match(/[\r\n]|\s(?:id|class|role)=|<style|<script|\(\(|\[:|id:/, svg)
    assert_include svg, "&#40;&#40;脚注)) &#91;&#58;contents] id&#58;hatenablog"
    root = REXML::Document.new(svg).root
    lines = root.get_elements("text")
    assert_equal source.lines(chomp: true).reject(&:empty?), lines.map { |line|
      assert_equal "preserve", line.attributes["xml:space"]
      line.children.map { |child| child.is_a?(REXML::Text) ? child.value : child.text }.join
    }
    assert_equal ["if if"], lines.first.get_elements("tspan").map(&:text)
    assert_equal %w[31 73 94 115], lines.map { |line| line.attributes["y"] }
    assert_equal "italic", lines[1].elements[1].attributes["font-style"]
    assert_equal "underline", lines[1].elements[1].attributes["text-decoration"]
  end

  def test_width_and_empty_input
    svg = Tintype::SVG.render("Ａ日a", [:text, 7], {}, @theme)
    assert_equal "74", REXML::Document.new(svg).root.attributes["width"]
    empty = Tintype::SVG.render("", [], {}, @theme)
    assert_empty REXML::Document.new(empty).root.get_elements("text")
  end

  def test_decorated_output
    theme = Tintype::Theme.new(:blog, @theme) do
      canvas border: "#aaa"
      frame chrome: :dots, radius: 4, padding: 20
      font family: 'a"b&c', size: 15, line_height: 1.6
    end
    svg = Tintype::SVG.render("if\n\nend", [:keyword, 7], {}, theme,
      title: "a\n<b>", line_numbers: true, highlight: [1, 2..3])
    root = REXML::Document.new(svg).root
    assert_equal 'a"b&c', root.attributes["font-family"]
    assert_equal 3, root.get_elements("circle").size
    assert_equal 3, root.get_elements("rect[@fill='#ffd']").size
    assert_equal 3, svg.scan("user-select:none").size
    assert_not_match(/[\r\n]/, svg)
    path = File.join(__dir__, "golden/decorated.svg")
    File.write(path, svg) if ENV["UPDATE_GOLDEN"] == "1"
    assert_equal File.read(path), svg
  end
end
