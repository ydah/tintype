# frozen_string_literal: true

module Tintype
  module Source
    ANSI = /
      (?:\e\[|\u009b)[0-?]*[\x20-\/]*[@-~] |
      (?:\e[\]PX^_]|[\u0090\u0098\u009d-\u009f])[^\a\e\u009c]*(?:\a|\e\\|\u009c) |
      \e[\x20-\/]*[0-~]
    /x
    CONTROLS = /[\x00-\x08\x0b-\x1f\x7f-\u009f\ufffe\uffff]/
    WIDE = /[\u1100-\u115f\u2329\u232a\u2e80-\ua4cf\uac00-\ud7a3\uf900-\ufaff\ufe10-\ufe19\ufe30-\ufe6f\uff01-\uff60\uffe0-\uffe6\u{1f300}-\u{1faff}\u{20000}-\u{3fffd}]/

    def self.normalize(source, tab_width)
      raise ArgumentError, "tab width must be a positive integer" unless tab_width.is_a?(Integer) && tab_width.positive?

      text = source.dup.force_encoding(Encoding::UTF_8)
      text.scrub!
      text.gsub!(/\r\n?/, "\n")
      text.delete_suffix!("\n")
      text.gsub!(ANSI, "")
      text.gsub!(CONTROLS, "")
      return text unless text.include?("\t")

      result = +""
      text.each_line do |line|
        column = 0
        line.split("\t", -1).each_with_index do |part, index|
          unless index.zero?
            spaces = tab_width - column % tab_width
            result << " " * spaces
            column += spaces
          end
          result << part
          column += columns(part)
        end
      end
      result
    end

    def self.columns(text)
      return text.bytesize if text.ascii_only?

      text.length + text.scan(WIDE).size
    end
  end
end
