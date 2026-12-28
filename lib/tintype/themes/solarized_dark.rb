# frozen_string_literal: true
# Palette (MIT) https://github.com/altercation/solarized#the-values

Tintype.theme :solarized_dark do
  canvas background: "#002b36", foreground: "#839496", highlight: "#073642"
  style :comment, "#586e75"
  style :string, "#2aa198"
  style :number, "#d33682"
  style :keyword, "#859900"
  style :type, "#b58900"
  style :function, "#268bd2"
  style :variable, "#cb4b16"
  style :operator, "#6c71c4"
  style :attribute, "#268bd2"
end
