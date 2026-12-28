# frozen_string_literal: true

require "test/unit"
require "tmpdir"
require "tintype"

class RegistryTest < Test::Unit::TestCase
  def test_builtin_palettes
    %i[github_light github_dark one_dark dracula solarized_light solarized_dark catppuccin_mocha].each do |name|
      theme = Tintype::THEMES.fetch(name)
      Tintype::Language::TOKENS.each do |token|
        assert_match(/\A#[a-f0-9]{6}\z/, theme.style_for(token).color, "#{name}.#{token}")
      end
    end
  end

  def test_theme_by_name_and_by_object
    Tintype.language(:grammar) do
      token :nonterminal, like: :function
      state(:root) { match "expr", :nonterminal }
    end
    blog = Tintype.theme :my_blog, extends: :github_dark do
      canvas background: "#101418", border: "#2a313a"
      frame radius: 4, padding: 20, chrome: :dots
      font size: 15, line_height: 1.6
      style :keyword, "#ff9e64", bold: true
      style :comment, "#7a8490", italic: true
      style :nonterminal, "#7dcfff"
    end
    svg = Tintype.svg("expr", lang: :grammar, theme: blog)
    assert_include svg, '<tspan fill="#7dcfff">expr</tspan>'
    assert_equal svg, Tintype.svg("expr", lang: :grammar, theme: :my_blog)
  end

  def test_invalid_names_never_become_paths
    ["../escape", "/root", "a/b", ".", "test.rb", "x\n", ""].each do |name|
      assert_raise(Tintype::UnknownTheme) { Tintype::THEMES.fetch(name) }
      assert_raise(Tintype::UnknownLanguage) { Tintype::LANGUAGES.fetch(name) }
    end
  end

  def test_load_path_plugin
    Dir.mktmpdir do |dir|
      lib = File.join(dir, "lib")
      FileUtils.mkdir_p(File.join(lib, "tintype/themes"))
      File.write(File.join(lib, "tintype/themes/sample.rb"), <<~CODE)
        Tintype.theme :sample do
          canvas background: "#abcd00"
        end
      CODE
      $LOAD_PATH.unshift(lib)
      Tintype.language(:plugin_test) { state(:root) {} }
      assert_include Tintype.svg("ok", lang: :plugin_test, theme: :sample), "#abcd00"
    ensure
      $LOAD_PATH.delete(lib)
    end
  end

  def test_config_takes_precedence_over_load_path_and_registration_wins_over_both
    old = ENV["XDG_CONFIG_HOME"]
    Dir.mktmpdir do |dir|
      ENV["XDG_CONFIG_HOME"] = dir
      [dir, File.join(dir, "lib")].each_with_index do |root, index|
        path = File.join(root, "tintype/languages")
        FileUtils.mkdir_p(path)
        File.write(File.join(path, "custom.rb"), <<~CODE)
          Tintype.language :custom, aliases: [:custom#{index}] do
            state(:root) {}
          end
        CODE
      end
      lib = File.join(dir, "lib")
      $LOAD_PATH.unshift(lib)
      assert_equal [:custom0], Tintype::LANGUAGES.fetch("custom").aliases
      replacement = Tintype.language(:custom) { state(:root) {} }
      assert_same replacement, Tintype::LANGUAGES.fetch(:custom)
    ensure
      $LOAD_PATH.delete(lib)
      ENV["XDG_CONFIG_HOME"] = old
    end
  end
end
