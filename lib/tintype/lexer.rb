# frozen_string_literal: true

module Tintype
  module Lexer
    def self.tokenize(source, state)
      scanner = StringScanner.new(source, fixed_anchor: true)
      tokens = []
      stack = []
      size = source.bytesize
      pos = 0
      while pos < size
        candidates = state.dispatch[source.getbyte(pos)]
        unless candidates
          scanner.skip(state.plain) || scanner.getch
          tokens << :text << (pos = scanner.pos)
          next
        end

        index = 0
        while (rule = candidates[index])
          if rule.kind == :leave_before
            break if !stack.empty? && scanner.match?(rule.pattern)
          elsif scanner.skip(rule.pattern)&.positive?
            break
          end
          index += 1
        end

        unless rule
          scanner.getch
          tokens << :text << (pos = scanner.pos)
          next
        end
        if rule.kind == :leave_before
          state = stack.pop
          next
        end

        finish = scanner.pos
        token = rule.token
        token = rule.words[source.byteslice(pos, finish - pos)] || token if rule.words
        tokens << token << (pos = finish)
        case rule.kind
        when :enter
          stack << state
          state = rule.state
        when :leave
          state = stack.pop || state
        end
      end
      tokens
    end
  end
end
