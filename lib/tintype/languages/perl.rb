# frozen_string_literal: true

Tintype.language :perl, aliases: %i[pl pm t] do
  state :root do
    line "#", :comment
    span '"', '"', :string, escape: "\\"
    span "'", "'", :string, escape: "\\"
    match(/[$@%](?:[A-Za-z_]\w*(?:::\w+)*|\{\w+\})|\$(?:\d+|#\w+|[!?@&$\/.])/, :variable)
    match(%r{s/(?:\\.|[^/\\\n])*/(?:\\.|[^/\\\n])*/[a-z]*}, :string)
    match(%r{(?:m|qr|(?<=[~=])|(?<=[~=] )|(?<=split ))/(?:\\.|[^/\\\n])*/[a-z]*}, :string)
    match(/0[xX][\h_]+|0[bB][01_]+|\d[\d_]*(?:\.\d[\d_]*)?(?:[eE][-+]?\d[\d_]*)?/, :number)
    match(/(?<=sub )[A-Za-z_]\w*/, :function)
    keywords = %w[continue do else elsif for foreach given goto if last local my next no our
                  package redo require return state sub unless until use when while]
    words(/[A-Za-z_]\w*(?=\s*\()/, default: :function, keyword: keywords)
    words(/[A-Za-z_]\w*/, keyword: keywords, constant: %w[undef __FILE__ __LINE__ __PACKAGE__],
      operator: %w[and cmp eq ge gt le lt ne not or xor],
      function: %w[chomp close die each exists grep join keys lc length map open pop print
                   printf push reverse say shift sort split sprintf uc unshift values warn])
    match(/[-+*%=!<>&|^~?.:]+|\//, :operator)
    match(/[{}()\[\];,]/, :punctuation)
  end
end
