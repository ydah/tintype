# frozen_string_literal: true

module Tintype
  class Error < StandardError; end
  class DefinitionError < Error; end
  class UnknownLanguage < Error; end
  class UnknownTheme < Error; end
end
