# frozen_string_literal: true
# Palette (MIT) https://github.com/altercation/solarized#the-values

Tintype.theme :solarized_light do
  canvas background: "#fdf6e3", foreground: "#657b83", highlight: "#eee8d5"
  style :comment, "#93a1a1"
  style :string, "#2aa198"
  style :number, "#d33682"
  style :keyword, "#859900"
  style :type, "#b58900"
  style :function, "#268bd2"
  style :variable, "#cb4b16"
  style :operator, "#6c71c4"
  style :attribute, "#268bd2"
end
