# frozen_string_literal: true

Tintype.language :ocaml, aliases: %i[ml mli] do
  state :root do
    enter "(*", :comment, :comment
    span '"', '"', :string, escape: "\\"
    span "{|", "|}", :string
    match(/'(?:\\(?:\d{3}|x\h\h|o[0-7]{3}|.)|[^'\\\n])'/, :string)
    match(/'[a-z_][\w']*/, :type)
    match(/(?:0[xX][\h_]+|0[oO][0-7_]+|0[bB][01_]+|\d[\d_]*(?:\.[\d_]*)?(?:[eE][-+]?[\d_]+)?)[lLn]?/, :number)
    enter(/(?:let|and)(?![\w'])/, :keyword, :binding)
    match(/[A-Z][\w']*/, :constant)
    words(/[a-z_][\w']*/,
      keyword: %w[as assert begin class constraint do done downto else end exception external
                  for fun function functor if in include inherit initializer lazy match method
                  module mutable new nonrec object of open or private rec sig struct then to try
                  type val virtual when while with],
      type: %w[bool bytes char float int list option result string unit],
      constant: %w[true false],
      operator: %w[asr land lor lsl lsr lxor mod])
    match(/[-+*\/%=!<>&|^~?@:$#.]+/, :operator)
    match(/[{}()\[\];,]/, :punctuation)
  end

  state :binding do
    leave(/(?:open|module|exception)(?![\w'])/, :keyword)
    match(/rec(?![\w'])/, :keyword)
    leave(/[a-z_][\w']*(?=\s+[\w(~?])/, :function)
    leave before: /\S/
  end

  state :comment do
    enter "(*", :comment, :comment
    leave "*)", :comment
    span '"', '"', :comment, escape: "\\"
    match(/[^(*"]+|[(*]/, :comment)
  end
end
