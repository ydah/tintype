# frozen_string_literal: true

require "test/unit"
require "open3"
require "tmpdir"
require "tintype"
require_relative "support/language_fixtures"

class CLITest < Test::Unit::TestCase
  def cli(*args, input: "", status: 0, env: {})
    out, err, result = Open3.capture3(env, RbConfig.ruby, "-Ilib", "exe/tintype", *args, stdin_data: input)
    assert_equal status, result.exitstatus, "#{args.inspect}: #{err}"
    if status.zero?
      assert_empty err
      out
    else
      assert_equal 1, err.lines.size, err
      err
    end
  end

  def test_extension_and_theme
    src = File.read("test/fixtures/calc.y", encoding: "UTF-8").sub("=>", "答え")
    Dir.mktmpdir do |dir|
      path = File.join(dir, "calc.y")
      File.write(path, src)
      assert_equal Tintype.html(src, lang: :lrama), cli(path, env: { "LANG" => "C", "LC_ALL" => "C" })
      file = File.join(dir, "calc.svg")
      assert_empty cli(path, "-t", "dracula", "-o", file)
      assert_equal Tintype.svg(src, lang: :lrama, theme: :dracula), File.read(file, encoding: "UTF-8")
    end
  end

  def test_console_and_layout
    src = "$ echo 日本語\n日本語\n"
    assert_equal Tintype.html(src, lang: :console), cli("-", "-l", "console", input: src, env: { "LANG" => "C" })
    src = "\tA\nB\nC\nD\nE\nF"
    expected = Tintype.svg(src, lang: :text, line_numbers: true, title: "Sample", highlight: [2, 4..6], tab_width: 3)
    assert_equal expected, cli("--lang", "text", "--format", "svg", "-n", "--title", "Sample",
                               "--highlight", "2,4-6", "--tab-width", "3", "-", input: src)
  end

  def test_source_extensions
    paths = LANGUAGE_FIXTURES.except(:text).transform_values { |file| "test/fixtures/#{file}" }
    expected = paths.map { |lang, path| Tintype.html(File.binread(path), lang:) }
    assert_equal expected.join("\n\n"), cli(*paths.values)
  end

  def test_multiple_inputs
    Dir.mktmpdir do |dir|
      paths = %w[a b].map { |name| File.join(dir, "#{name}.y") }
      paths.each { |path| File.write(path, File.basename(path)) }
      expected = paths.map { |path| Tintype.svg(File.basename(path), lang: :lrama) }
      assert_equal expected.join("\n\n"), cli(*paths, "-f", "svg")
      out = File.join(dir, "out/")
      assert_empty cli(*paths, "-f", "svg", "-o", out)
      assert_equal expected, Dir["#{out}*.svg"].sort.map { |file| File.read(file) }
    end
  end

  def test_check_and_load_custom_definitions
    Dir.mktmpdir do |dir|
      language = File.join(dir, "my_lang.rb")
      theme = File.join(dir, "my_theme.rb")
      file = File.join(dir, "foo.my")
      File.write(language, "Tintype.language(:mine, aliases: [:my]) { state(:root) { match 'x', :keyword } }")
      File.write(theme, 'Tintype.theme(:mine) { style :keyword, "#ab0123" }')
      File.write(file, "x")
      cli("check", language)
      assert_include cli("-r", language, "--require", theme, file, "--theme", "mine"), '#ab0123'
      File.write(language, "Tintype.language(:mine) { state(:root) { enter 'x', :missing } }")
      assert_include cli("check", language, status: 1), "my_lang.rb:1"
      File.write(language, "Tintype.language(:mine) {")
      assert_include cli("check", language, status: 1), "my_lang.rb"
    end
  end

  def test_check_warns_about_non_linear_pattern
    Dir.mktmpdir do |dir|
      file = File.join(dir, "slow.rb")
      File.write(file, 'Tintype.language(:slow) { state(:root) { match(/(a+)\1/) } }')
      _, err, result = Open3.capture3(RbConfig.ruby, "-Ilib", "exe/tintype", "check", file)
      assert_predicate result, :success?
      assert_match(/slow\.rb:1.*warning/, err)
    end
  end

  def test_check_builtins
    names = Tintype::LANGUAGE_ALIASES.keys.map(&:to_s)
    _, err, result = Open3.capture3(RbConfig.ruby, "-Ilib", "exe/tintype", "check", *names)
    assert_predicate result, :success?, err
    assert_empty err if RUBY_VERSION >= "4.1"
  end

  def test_commands
    list = cli("list")
    Tintype::LANGUAGE_ALIASES.each_key { |name| assert_include list, name.to_s }
    assert_include list, "catppuccin_mocha"
    assert_include cli("-h"), "--highlight"
    assert_equal Tintype::VERSION, cli("--version").strip
  end

  def test_errors
    assert_include cli("-l", "nothing", "-", status: 1), "nothing"
    assert_include cli("-t", "missing", "-", status: 1), "missing"
    cli("missing.c", status: 1)
    [[], ["--oops"], ["-f", "jpeg", "-"], ["--tab-width", "0", "-"],
     ["--highlight", "3-2", "-"], ["-l"], ["check"]].each { |args| cli(*args, status: 2) }
  end

  def test_batch_does_not_overwrite_inputs
    Dir.mktmpdir do |dir|
      src = File.join(dir, "a.y")
      dst = File.join(dir, "a.svg")
      File.write(src, "%token")
      File.write(dst, "existing input")
      cli(src, dst, "-f", "svg", "-l", "text", "-o", dir, status: 2)
      assert_equal "existing input", File.read(dst)

      other = File.join(dir, "b.y")
      File.write(other, "NUM")
      File.link(dst, File.join(dir, "b.svg"))
      cli(src, other, "-f", "svg", "-o", dir, status: 2)
      assert_equal "existing input", File.read(dst)
    end
  end
end
