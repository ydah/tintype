# frozen_string_literal: true

require "strscan"

module Tintype
  class FirstBytes
    ALL = (0..255).to_a.freeze
    HIGH = (128..255).to_a.freeze
    ASCII = (0..127).map(&:chr).freeze
    ASSERTION = [[], true].freeze
    QUANTIFIER = /(?:[?*+]|\{\d*,\d+\}|\{\d+,?\})[?+]?/
    OPTIONAL = /\A(?:[?*]|\{0*[,}]|\{\d+\}\?)/

    def self.for(pattern)
      return ALL if pattern.options.anybits?(Regexp::IGNORECASE | Regexp::EXTENDED)

      catch(:unsupported) do
        bytes, nullable = new(pattern.source).expression
        nullable ? ALL : bytes.uniq
      end
    end

    def initialize(source)
      @scanner = StringScanner.new(source)
    end

    def expression
      bytes = []
      nullable = false
      loop do
        optional = true
        until @scanner.eos? || @scanner.check(/[|)]/)
          first, empty = atom(optional)
          bytes.concat(first) if optional
          quantifier = @scanner.scan(QUANTIFIER)
          optional &&= empty || quantifier&.match?(OPTIONAL)
        end
        nullable ||= optional
        break unless @scanner.skip(/\|/)
      end
      [bytes, nullable]
    end

    private

    def atom(leading)
      if @scanner.skip(/(?:\^|\$|\\[Abz])/)
        ASSERTION
      elsif (group = @scanner.scan(/\((?:\?(?:<?[!=]|:)|(?!\?))/))
        nested = expression
        throw :unsupported, ALL unless @scanner.skip(/\)/)
        group.end_with?("=", "!") ? ASSERTION : nested
      elsif (set = @scanner.scan(/\[(?!\^\])(?:\\.|[^\[\]\\])+\]|\\[dwshnt]/m))
        throw :unsupported, ALL if set.include?("&&") || set.match?(/\\(?![dwshnt])[a-zA-Z0-9]/)
        return [[], false] unless leading

        pattern = Regexp.new(set)
        bytes = ASCII.select { |char| pattern.match?(char) }.map!(&:ord)
        bytes.concat(HIGH) if set.start_with?("[^") || set.include?("\\w") || !set.ascii_only?
        [bytes, false]
      elsif @scanner.skip(/\./)
        [ALL, false]
      else
        char = @scanner.scan(/\\[^a-zA-Z0-9]|[^\[(\\*+?{]/)
        throw :unsupported, ALL unless char
        [[char.delete_prefix("\\").getbyte(0)], false]
      end
    end
  end
end
