# frozen_string_literal: true

module Tintype
  class Compiler
    State = Struct.new(:rules, :dispatch, :plain)
    attr_reader :states, :tokens

    def initialize(language)
      @compiled = {}
      @first_bytes = Hash.new { |cache, pattern| cache[pattern] = FirstBytes.for(pattern) }
      @declarations = language.declarations.dup
      @states = language.definitions.keys.to_h { |name| [name, compile(language, name)] }
      @tokens = @declarations.transform_values(&:first)
      @declarations.each do |name, (_, location)|
        token = name
        seen = {}
        until Language::TOKENS.include?(token)
          if seen[token] || !@tokens.key?(token)
            raise DefinitionError, "#{location}: link :#{name} to a standard token (invalid like: :#{token})"
          end
          seen[token] = true
          token = @tokens[token]
        end
      end
    end

    private

    def compile(language, name)
      key = [language, name]
      return @compiled[key] if @compiled.key?(key)

      # An enter rule can point back to a state still being compiled.
      state = @compiled[key] = State.new([], Array.new(256))
      expand(state, language, name, [key])
      state.rules.each do |rule|
        @first_bytes[rule.pattern].each do |byte|
          (state.dispatch[byte] ||= []) << rule
        end
      end
      state.plain = plain_pattern(state.dispatch)
      state
    end

    def expand(state, language, name, path)
      language.definitions.fetch(name).each do |rule|
        if rule.is_a?(Language::Include)
          included = LANGUAGES.fetch(rule.language)
          key = [included, rule.state]
          if path.include?(key)
            raise DefinitionError, "#{rule.location}: remove circular include of #{included.name}.#{rule.state}"
          end
          check_state(included, rule)
          included.declarations.each { |token, value| @declarations[token] ||= value }
          expand(state, included, rule.state, path + [key])
        elsif rule.kind == :enter
          check_state(language, rule)
          state.rules << rule.with(state: compile(language, rule.state))
        else
          state.rules << rule
        end
      end
    end

    def check_state(language, rule)
      return if language.definitions.key?(rule.state)

      raise DefinitionError, "#{rule.location}: define state :#{rule.state} in #{language.name}"
    end

    def plain_pattern(dispatch)
      return /.+/m if dispatch.none?

      if dispatch.drop(128).any?
        plain = (0...128).reject { |byte| dispatch[byte] }
        return /(?!)/ if plain.empty?

        /[#{Regexp.escape(plain.pack("C*"))}]+/
      else
        starters = (0...128).select { |byte| dispatch[byte] }
        /[^#{Regexp.escape(starters.pack("C*"))}]+/
      end
    end
  end
end
