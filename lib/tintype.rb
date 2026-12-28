# frozen_string_literal: true

require "strscan"
require_relative "tintype/version"
require_relative "tintype/errors"
require_relative "tintype/registry"
require_relative "tintype/language"
require_relative "tintype/first_bytes"
require_relative "tintype/compiler"
require_relative "tintype/lexer"
require_relative "tintype/source"
require_relative "tintype/theme"
require_relative "tintype/svg"

module Tintype
  def self.language(name, aliases: [], &block)
    LANGUAGES.register(name, Language.new(name, aliases, &block), aliases)
  end

  def self.theme(name, extends: nil, &block)
    parent = THEMES.fetch(extends) if extends
    THEMES.register(name, Theme.new(name, parent, &block))
  end

  def self.svg(source, lang:, theme: :github_dark, title: nil, line_numbers: false, highlight: [], tab_width: 8)
    source = Source.normalize(source, tab_width)
    language = LANGUAGES.fetch(lang)
    theme = THEMES.fetch(theme) unless theme.is_a?(Theme)
    tokens = Lexer.tokenize(source, language.root)
    SVG.render(source, tokens, language.tokens, theme, title:, line_numbers:, highlight:)
  end

  def self.html(source, **options)
    %(<div style="overflow-x:auto;margin:1em 0">#{svg(source, **options)}</div>)
  end
end
