# frozen_string_literal: true

require "test/unit"
require "tintype"
require_relative "support/naive_lexer"

class LexerTest < Test::Unit::TestCase
  def test_fixed_anchors_words_and_lookbehind
    language = Tintype.language :identifiers do
      state :root do
        match(/^x/, :variable)
        match(/(?<=\.)(\w+)/, :attribute)
        words(/\w+/, default: :function, keyword: %w[if])
        match "."
      end
    end
    assert_equal [:variable, 1, :text, 2, :attribute, 3, :text, 4, :keyword, 6, :text, 7, :function, 8],
      Tintype::Lexer.tokenize("x.x if x", language.root)
  end

  def test_zero_width_matches_do_not_stall
    language = Tintype.language :lookahead do
      state :root do
        leave before: /./
        match(/(?=x)/, :error)
        enter "x", :body
      end
      state(:body) { leave before: /(?=x)/ }
    end
    assert_equal [:text, 1, :text, 2], Tintype::Lexer.tokenize("xx", language.root)
  end

  def test_dispatch_matches_ordered_scan
    random = Random.new(20261228)
    {lrama: "calc.y", c: "example.c", shell: "example.sh", console: "example.console", text: "example.txt"}.each do |name, file|
      state = Tintype::LANGUAGES.fetch(name).root
      original = File.read(File.join(__dir__, "fixtures", file), encoding: "UTF-8")
      compare(original, state)
      chars = original.chars + ["あ", "\\", '"', "}", "é", "\n", "\t"]
      1_000.times do
        source = original.dup
        random.rand(1..5).times do
          source[random.rand(0..source.size), random.rand(0..8)] = chars.sample(random: random)
        end
        compare(source, state)
      end
    end
  end

  private

  def compare(source, state)
    actual = Tintype::Lexer.tokenize(source, state)
    assert_equal source.bytesize, actual.last || 0
    assert_equal coalesce_text(NaiveLexer.tokenize(source, state)), coalesce_text(actual), source
  end

  def coalesce_text(tokens)
    result = []
    tokens.each_slice(2) do |kind, offset|
      if kind == :text && result[-2] == :text
        result[-1] = offset
      else
        result << kind << offset
      end
    end
    result
  end
end
