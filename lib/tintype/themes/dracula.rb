# frozen_string_literal: true
# Palette (MIT) https://github.com/dracula/dracula-theme#color-palette-oss

Tintype.theme :dracula do
  canvas background: "#282a36", foreground: "#f8f8f2", highlight: "#44475a"
  style :comment, "#6272a4"
  style :string, "#f1fa8c"
  style :number, "#bd93f9"
  style :keyword, "#ff79c6"
  style :type, "#8be9fd"
  style :function, "#50fa7b"
  style :variable, "#ffb86c"
  style :operator, "#ff79c6"
  style :attribute, "#50fa7b"
end
