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

  def test_ruby
    tokens = tokenize(:ruby, <<~'CODE')
      class Report
        def ok?
          @count / 2 > 1 && @@status == :ready && $name =~ /ok/i
        end
      end
    CODE
    assert_equal %w[class def end end], tokens[:keyword]
    assert_equal ["Report"], tokens[:constant]
    assert_equal ["ok?"], tokens[:function]
    assert_equal %w[@count @@status $name], tokens[:variable]
    assert_equal [":ready"], tokens[:symbol]
    assert_equal ["/ok/i"], tokens[:string]
    assert_include tokens[:operator], "/"
  end

  def test_python
    tokens = tokenize(:python, <<~'CODE')
      @cache
      def label(n: int = 0):
          """A label.
          # still a string"""
          return f"#{n}" if n else None  # empty
    CODE
    assert_equal ["@cache"], tokens[:attribute]
    assert_equal ["label"], tokens[:function]
    assert_equal ["int"], tokens[:type]
    assert_equal %w[def return if else], tokens[:keyword]
    assert_equal ["None"], tokens[:constant]
    assert_equal ["# empty"], tokens[:comment]
    assert_equal ["\"\"\"A label.\n    # still a string\"\"\"", 'f"#{n}"'], tokens[:string]
    assert_equal ["@"], tokenize(:python, "left@right")[:operator]
  end

  def test_perl
    tokens = tokenize(:perl, <<~'CODE')
      sub clean {
          my ($text) = @_;
          my %counts;
          $text =~ s/foo/bar/g;
          return $text =~ /bar/i;
      }
    CODE
    assert_equal %w[sub my my return], tokens[:keyword]
    assert_equal ["clean"], tokens[:function]
    assert_equal %w[$text @_ %counts $text $text], tokens[:variable]
    assert_equal %w[s/foo/bar/g /bar/i], tokens[:string]
    assert_equal ["%"], tokenize(:perl, "5%2")[:operator]
  end

  def test_cpp
    tokens = tokenize(:cpp, <<~'CODE')
      #include <vector>
      template <typename T> class Box {};
      constexpr auto ptr = nullptr;
      int n = get<int>(0b10'01); // four bits
      auto s = R"("quoted" // literal)";
    CODE
    assert_equal ["#include"], tokens[:preprocessor]
    assert_equal %w[template typename class constexpr], tokens[:keyword]
    assert_equal %w[auto int int auto], tokens[:type]
    assert_equal ["nullptr"], tokens[:constant]
    assert_equal ["get"], tokens[:function]
    assert_equal ["0b10'01"], tokens[:number]
    assert_equal ['R"("quoted" // literal)"'], tokens[:string]
    assert_equal ["// four bits"], tokens[:comment]
    assert_equal ["/* inline */"], tokenize(:cpp, "1+/* inline */2")[:comment]
  end

  def test_ocaml
    tokens = tokenize(:ocaml, <<~'CODE')
      (* outer (* inner *) "*)" *)
      let rec head (xs : 'a list) =
        match xs with [] -> None | x :: _ -> Some x
      let c = 'a'
    CODE
    assert_equal '(* outer (* inner *) "*)" *)', tokens[:comment].join
    assert_equal %w[let rec match with let], tokens[:keyword]
    assert_equal ["head"], tokens[:function]
    assert_equal %w['a list], tokens[:type]
    assert_equal %w[None Some], tokens[:constant]
    assert_equal ["'a'"], tokens[:string]
    assert_equal %w[let open in], tokenize(:ocaml, "let open List in map f xs")[:keyword]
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
