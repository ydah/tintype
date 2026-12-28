# frozen_string_literal: true

module Tintype
  class Theme
    Style = Data.define(:color, :bold, :italic, :underline)
    FALLBACK = {
      escape: :string, inserted: :string, constant: :number, attribute: :variable,
      preprocessor: :keyword, error: :keyword, deleted: :error, muted: :comment,
      operator: :text, punctuation: :text
    }.freeze
    DEFAULTS = {
      background: "#fff", highlight: "#fff8c5", border: nil,
      radius: 8, padding: 16, chrome: :none,
      family: "ui-monospace,SFMono-Regular,Menlo,Consolas,'Noto Sans Mono CJK JP',monospace",
      size: 14, line_height: 1.5
    }.freeze

    attr_reader :name, :settings, :styles

    def initialize(name, parent = nil, &block)
      @name = name
      @settings = (parent ? parent.settings : DEFAULTS).dup
      @styles = parent ? parent.styles.dup : { text: Style.new("#000", false, false, false) }
      instance_eval(&block) if block
    end

    def canvas(background: @settings[:background], foreground: nil, muted: nil, border: @settings[:border],
               highlight: @settings[:highlight])
      @settings.merge!(background:, border:, highlight:)
      style :text, foreground if foreground
      style :muted, muted if muted
    end

    def frame(radius: @settings[:radius], padding: @settings[:padding], chrome: @settings[:chrome])
      raise ArgumentError, "chrome must be :none or :dots" unless %i[none dots].include?(chrome)
      raise ArgumentError, "radius and padding must be nonnegative" unless radius >= 0 && padding >= 0

      @settings.merge!(radius:, padding:, chrome:)
    end

    def font(family: @settings[:family], size: @settings[:size], line_height: @settings[:line_height])
      raise ArgumentError, "size and line height must be positive" unless size.positive? && line_height.positive?

      @settings.merge!(family:, size:, line_height:)
    end

    def style(token, color, bold: false, italic: false, underline: false)
      @styles[token] = Style.new(color, bold, italic, underline)
    end

    def style_for(token, likes = {})
      until @styles.key?(token)
        token = likes[token] || FALLBACK[token] || :text
      end
      @styles[token]
    end
  end
end
