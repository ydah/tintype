# frozen_string_literal: true

module Tintype
  class Language
    TOKENS = %i[text comment string escape number keyword constant type function variable
                attribute preprocessor operator punctuation inserted deleted error muted].freeze
    Rule = Data.define(:kind, :pattern, :token, :state, :words, :location)
    Include = Data.define(:language, :state, :location)

    attr_reader :name, :aliases, :definitions, :declarations

    def initialize(name, aliases, &block)
      @name = name
      @aliases = aliases
      @definitions = {}
      @declarations = {}
      instance_eval(&block)
      unless @definitions.key?(:root)
        raise DefinitionError, "#{block.source_location.join(':')}: define a :root state for #{name}"
      end
    end

    def token(name, like:)
      location = caller_locations(1, 1).first
      if TOKENS.include?(name)
        raise DefinitionError, "#{location}: choose a custom name instead of standard token :#{name}"
      end
      @declarations[name] = [like, location]
    end

    def state(name, &block)
      rules = Rules.new
      rules.instance_eval(&block)
      @definitions[name] = rules.entries
    end

    def root
      states.fetch(:root)
    end

    def states
      compiled.states
    end

    def tokens
      compiled.tokens
    end

    private

    def compiled
      @compiled ||= Compiler.new(self)
    end

    class Rules
      attr_reader :entries

      def initialize
        @entries = []
      end

      def match(pattern, token = :text)
        add(:match, pattern, token)
      end

      def words(pattern, default: :text, **groups)
        lookup = {}
        groups.each { |token, names| names.each { |name| lookup[name] = token } }
        add(:match, pattern, default, words: lookup)
      end

      def span(open, close, token = :text, escape: nil)
        body = if escape
          prefix = Regexp.escape(escape)
          /(?:#{prefix}(?:.|\z)|(?!#{prefix}).)*?/m
        else
          /.*?/m
        end
        add(:match, /#{Regexp.escape(open)}#{body.source}(?:#{Regexp.escape(close)}|\z)/m, token)
      end

      def line(open, token = :text)
        add(:match, /#{Regexp.escape(open)}[^\n]*/, token)
      end

      def enter(pattern, token = :text, state)
        add(:enter, pattern, token, state: state)
      end

      def leave(pattern = nil, token = :text, before: nil)
        before ? add(:leave_before, before, token) : add(:leave, pattern, token)
      end

      def include(language, state = :root)
        @entries << Include.new(language, state, caller_locations(1, 1).first)
      end

      private

      def add(kind, pattern, token, state: nil, words: nil)
        location = caller_locations(2, 1).first
        pattern = Regexp.new(Regexp.escape(pattern)) if pattern.is_a?(String)
        unless pattern.is_a?(Regexp)
          raise DefinitionError, "#{location}: supply a string or regexp"
        end
        if pattern.fixed_encoding? && pattern.encoding != Encoding::UTF_8
          raise DefinitionError, "#{location}: use a UTF-8 compatible pattern"
        end
        if kind != :leave_before && pattern.match?("")
          raise DefinitionError, "#{location}: use a pattern that cannot match the empty string"
        end
        @entries << Rule.new(kind, pattern, token, state, words, location)
      end
    end
  end
end
