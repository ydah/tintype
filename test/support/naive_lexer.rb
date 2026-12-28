# frozen_string_literal: true

module NaiveLexer
  def self.tokenize(source, state)
    scanner = StringScanner.new(source, fixed_anchor: true)
    tokens = []
    stack = []
    until scanner.eos?
      start = scanner.pos
      rule = state.rules.find do |candidate|
        if candidate.kind == :leave_before
          !stack.empty? && scanner.check(candidate.pattern)
        else
          scanner.skip(candidate.pattern)&.positive?
        end
      end

      case rule&.kind
      when nil
        scanner.getch
      when :enter
        stack.push(state)
        state = rule.state
      when :leave
        state = stack.pop || state
      when :leave_before
        state = stack.pop
        next
      end

      word = rule&.words&.[](source.byteslice(start...scanner.pos))
      tokens << (word || rule&.token || :text) << scanner.pos
    end
    tokens
  end
end
