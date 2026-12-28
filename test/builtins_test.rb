# frozen_string_literal: true

require "test/unit"
require "tintype"
require "rexml/document"
require_relative "support/language_fixtures"

class BuiltinsTest < Test::Unit::TestCase
  def test_aliases
    Tintype::LANGUAGE_ALIASES.each do |name, aliases|
      language = Tintype::LANGUAGES.fetch(name)
      assert_equal aliases, language.aliases
      aliases.each { |key| assert_same language, Tintype::LANGUAGES.fetch(key) }
    end
  end

  def test_extension_loads_only_the_requested_language_before_compilation
    output = IO.popen([RbConfig.ruby, "-Ilib", "-rtintype", "-e", <<~CODE], &:read)
      Tintype::LANGUAGES.fetch(:y)
      puts Tintype::LANGUAGES.registered.keys
    CODE
    assert_equal "lrama\n", output
  end

  def test_lrama
    tokens = tokenize(:lrama, <<~'CODE')
      %rule list(X)
      %inline
      expr[left]: NUM { if ($1) { puts("}"); } $$ = $left; } | OTHER
    CODE
    assert_equal %w[%rule %inline if], tokens[:keyword]
    assert_equal %w[list expr], tokens[:nonterminal]
    assert_equal %w[$1 $$ $left], tokens[:semantic_value]
    assert_equal ['"}"'], tokens[:string]
    assert_equal %w[X NUM OTHER], tokens[:terminal]
  end

  def test_shell
    tokens = tokenize(:shell, <<~'CODE')
      VAR="abc def" env | grep -i "$VAR" \
        && echo ok 2>/dev/null # Done ✓
    CODE
    assert_equal %w[VAR], tokens[:variable]
    assert_equal ['"abc def"', '"$VAR"'], tokens[:string]
    assert_equal %w[env grep echo], tokens[:command]
    assert_equal ["|", "\\\n", "&&", "2>"], tokens[:operator]
    assert_equal ["-i"], tokens[:option]
    assert_equal ["# Done ✓"], tokens[:comment]
  end

  def test_console_uses_shell_colors_only_on_prompt_lines
    html = Tintype.html("$ ls -l\nls output", lang: :console)
    assert_include html, '<tspan fill="#d2a8ff">ls </tspan>'
    assert_include html, '<tspan fill="#79c0ff">-l</tspan>'
    assert_include html, '<tspan fill="#9198a1">ls output</tspan>'
    assert_equal %w[ls echo], tokenize(:console, "$ ls\nplain\n% echo")[:command]
  end

  def test_console_continuation_after_a_pipe
    tokens = tokenize(:console, "$ A=VAR=B echo abc | \\\n  grep abc\nabc")
    assert_equal %w[echo grep], tokens[:command]
    assert_equal ["A"], tokens[:variable]
    assert_equal ["VAR=B"], tokens[:string]
    assert_equal ["abc"], tokens[:output]
  end

  def test_html_preserves_source
    assert_equal Tintype::LANGUAGE_ALIASES.keys.sort, LANGUAGE_FIXTURES.keys.sort
    LANGUAGE_FIXTURES.each do |lang, file|
      source = File.read(File.join(__dir__, "fixtures", file))
      source << "\n日本語のテスト\n"
      html = Tintype.html(source, lang:)
      assert_not_match(/[\r\n]|\s(?:id|class)=|<style|<script/, html)
      div = REXML::Document.new(html).root
      assert_include div.attributes["style"], "overflow-x:auto"
      lines = div.get_elements("svg/text").map do |line|
        line.children.map { |part| part.is_a?(REXML::Text) ? part.value : part.text }.join
      end
      assert_equal source.lines(chomp: true).reject(&:empty?), lines
    end
  end

  private

  def tokenize(lang, source)
    tokens = Hash.new { |h, k| h[k] = [] }
    start = 0
    Tintype::Lexer.tokenize(source, Tintype::LANGUAGES.fetch(lang).root).each_slice(2) do |token, finish|
      tokens[token] << source.byteslice(start...finish)
      start = finish
    end
    tokens
  end
end
