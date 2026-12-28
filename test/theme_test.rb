# frozen_string_literal: true

require "test/unit"
require "tintype/theme"

class ThemeTest < Test::Unit::TestCase
  def test_fallbacks
    theme = Tintype::Theme.new(:base) do
      canvas foreground: "#111"
      style :string, "#222"
      style :variable, "#333"
      style :number, "#444"
      style :keyword, "#555"
      style :comment, "#666"
    end

    {
      text: %i[operator punctuation], string: %i[escape inserted], variable: [:attribute],
      number: [:constant], keyword: %i[preprocessor error deleted], comment: [:muted]
    }.each do |base, tokens|
      tokens.each { |token| assert_equal theme.style_for(base), theme.style_for(token) }
    end
    assert_equal "#333", theme.style_for(:switch, switch: :option, option: :attribute).color
  end

  def test_child_can_override_styles_without_changing_its_parent
    parent = Tintype::Theme.new(:base) do
      style :function, "#abc", italic: true
      style :keyword, "#def"
    end
    child = Tintype::Theme.new(:blog, parent) do
      style :nonterminal, "#123"
      style :keyword, "#456", bold: true
    end
    assert_equal "#abc", parent.style_for(:nonterminal, nonterminal: :function).color
    assert_equal "#123", child.style_for(:nonterminal, nonterminal: :function).color
    assert_equal "#def", parent.style_for(:keyword).color
    assert_equal "#456", child.style_for(:deleted).color
    assert_predicate child.style_for(:function), :italic
  end
end
