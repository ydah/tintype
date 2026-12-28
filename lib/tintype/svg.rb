# frozen_string_literal: true

module Tintype
  module SVG
    ESCAPES = {
      "&" => "&amp;", "<" => "&lt;", ">" => "&gt;", "(" => "&#40;", "[" => "&#91;", ":" => "&#58;", '"' => "&quot;"
    }.freeze
    TEXT = Regexp.union(ESCAPES.keys - ['"'])
    ATTRIBUTE = Regexp.union(ESCAPES.keys)

    module_function

    def render(source, tokens, likes, theme, title: nil, line_numbers: false, highlight: [])
      settings = theme.settings
      size = settings[:size]
      padding = settings[:padding]
      cell = size * 0.6
      line_height = size * settings[:line_height]
      lines = source.split("\n", -1)
      gutter = line_numbers ? (lines.size.to_s.size + 2) * cell : 0
      title = Source.normalize(title, 8).tr("\n", " ") if title
      dots = settings[:chrome] == :dots
      header = title || dots ? (line_height + cell).ceil : 0
      title_x = padding + (dots ? 4 * size : 0)
      content = (lines.map { |line| Source.columns(line) }.max || 0) * cell + gutter
      width = [content + padding * 2, title_x + Source.columns(title.to_s) * cell + padding].max.ceil
      height = (lines.size * line_height + header + padding * 2).ceil
      foreground = theme.style_for(:text).color
      muted = attribute(theme.style_for(:muted).color)

      svg = +%(<svg xmlns="http://www.w3.org/2000/svg" width="#{width}" height="#{height}" viewBox="0 0 #{width} #{height}")
      svg << %( font-family="#{attribute(settings[:family])}" font-size="#{size}" fill="#{attribute(foreground)}">)
      svg << %(<rect width="100%" height="100%" rx="#{settings[:radius]}" fill="#{attribute(settings[:background])}")
      svg << %( stroke="#{attribute(settings[:border])}") if settings[:border]
      svg << "/>"
      if dots
        %i[error number inserted].each_with_index do |token, index|
          color = attribute(theme.style_for(token).color)
          cx = padding + (index + 0.5) * size
          svg << %(<circle cx="#{cx}" cy="#{(padding + header) / 2.0}" r="#{(size * 0.35).round(2)}" fill="#{color}"/>)
        end
      end
      if title
        svg << %(<text x="#{title_x}" y="#{(padding + size * 0.7).round}" xml:space="preserve")
        svg << %( font-size="#{(size * 0.85).round}" fill="#{muted}">#{escape(title)}</text>)
        divider = settings[:border] ? attribute(settings[:border]) : muted
        svg << %(<rect y="#{header + padding / 2}" width="100%" height="1" fill="#{divider}"/>)
      end

      styles = Hash.new { |cache, token| cache[token] = span(theme.style_for(token, likes), foreground) }
      highlight_color = attribute(settings[:highlight]) unless highlight.empty?
      offset = index = 0
      x = (padding + gutter).round
      lines.each_with_index do |line, row|
        top = padding + header + row * line_height
        y = (top + line_height * 0.7).round
        if highlight.any? { |n| n === row + 1 }
          svg << %(<rect y="#{top.round}" width="100%" height="#{line_height.round}" fill="#{highlight_color}"/>)
        end
        if line_numbers
          svg << %(<text x="#{(x - 2 * cell).round}" y="#{y}" xml:space="preserve")
          svg << %( text-anchor="end" style="user-select:none" fill="#{muted}">#{row + 1}</text>)
        end
        unless line.empty?
          svg << %(<text x="#{x}" y="#{y}" xml:space="preserve">)
          index = render_line(svg, source, offset, offset + line.bytesize, tokens, index, styles)
          svg << "</text>"
        end
        offset += line.bytesize + 1
      end
      svg << "</svg>"
    end

    def render_line(svg, source, pos, limit, tokens, index, styles)
      index += 2 while tokens[index + 1] <= pos
      current = nil
      while pos < limit
        finish = tokens[index + 1]
        finish = limit if finish > limit
        part = source.byteslice(pos, finish - pos)
        style = styles[tokens[index]]
        if style != current && !part.match?(/\A +\z/)
          svg << "</tspan>" if current
          svg << style if style
          current = style
        end
        svg << escape(part)
        pos = finish
        index += 2 if pos < limit
      end
      svg << "</tspan>" if current
      index
    end

    def span(style, foreground)
      return if style.color == foreground && !style.bold && !style.italic && !style.underline

      tag = +%(<tspan fill="#{attribute(style.color)}")
      tag << ' font-weight="bold"' if style.bold
      tag << ' font-style="italic"' if style.italic
      tag << ' text-decoration="underline"' if style.underline
      tag << ">"
    end

    def attribute(value)
      value.tr("\r\n", " ").gsub(ATTRIBUTE, ESCAPES)
    end

    def escape(text)
      text.match?(TEXT) ? text.gsub(TEXT, ESCAPES) : text
    end
  end
end
