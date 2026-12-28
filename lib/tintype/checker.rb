# frozen_string_literal: true

module Tintype
  module Checker
    def self.check(inputs)
      languages = inputs.flat_map do |input|
        next LANGUAGES.fetch(input) unless input.end_with?(".rb") || input.include?("/")

        previous = LANGUAGES.registered.values
        load File.expand_path(input)
        added = LANGUAGES.registered.values - previous
        raise DefinitionError, "#{input}: expected a Tintype.language definition" if added.empty?
        added
      end

      states = languages.flat_map { |language| language.states.values }
      seen = {}.compare_by_identity
      checked = {}
      while (state = states.pop)
        next if seen[state]
        seen[state] = true
        state.rules.each do |rule|
          states << rule.state if rule.state
          next if checked[rule.location]
          checked[rule.location] = true
          unless Regexp.linear_time?(rule.pattern)
            warn "#{rule.location.path}:#{rule.location.lineno}: warning: #{rule.pattern.inspect} may take more than linear time"
          end
        end
      end
    end
  end
end
