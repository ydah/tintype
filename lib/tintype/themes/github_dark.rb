# frozen_string_literal: true
# Palette (MIT) https://github.com/primer/primitives/blob/main/src/tokens/base/color/dark/dark.json5

Tintype.theme :github_dark do
  canvas background: "#0d1117", foreground: "#f0f6fc", highlight: "#212830"
  style :comment, "#9198a1"
  style :string, "#a5d6ff"
  style :number, "#79c0ff"
  style :keyword, "#ff7b72"
  style :type, "#ffa657"
  style :function, "#d2a8ff"
  style :variable, "#ffa657"
  style :operator, "#ff7b72"
  style :attribute, "#79c0ff"
end
