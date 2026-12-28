# frozen_string_literal: true

require "strscan"
require_relative "tintype/version"
require_relative "tintype/errors"
require_relative "tintype/registry"
require_relative "tintype/language"
require_relative "tintype/first_bytes"
require_relative "tintype/compiler"
require_relative "tintype/lexer"

module Tintype
  def self.language(name, aliases: [], &block)
    LANGUAGES.register(name, Language.new(name, aliases, &block), aliases)
  end
end
