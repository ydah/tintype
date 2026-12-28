# frozen_string_literal: true
# Palette (MIT) https://github.com/primer/primitives/blob/main/src/tokens/base/color/light/light.json5

Tintype.theme :github_light do
  canvas background: "#ffffff", foreground: "#1f2328", highlight: "#fff8c5"
  style :comment, "#59636e"
  style :string, "#0a3069"
  style :number, "#0550ae"
  style :keyword, "#cf222e"
  style :type, "#953800"
  style :function, "#6639ba"
  style :variable, "#953800"
  style :operator, "#cf222e"
  style :attribute, "#0550ae"
end
