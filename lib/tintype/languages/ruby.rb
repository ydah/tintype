# frozen_string_literal: true

Tintype.language :ruby, aliases: %i[rb rbw rake gemspec ru] do
  token :symbol, like: :constant

  state :root do
    match(/^=begin\b.*?(?:^=end\b[^\n]*|\z)/m, :comment)
    line "#", :comment
    span "'", "'", :string, escape: "\\"
    span '"', '"', :string, escape: "\\"
    # shortcut: recognize regexes in expression-opening positions, use a parser for ambiguous command arguments.
    match(%r{(?:^|(?<=[=~!(\[:,])|(?<=[=~!(\[:,] ))/(?:\\.|[^/\\\n])*/[imxounes]*}, :string)
    match(/0[xX][\h_]+|0[bB][01_]+|0[oO][0-7_]+|\d[\d_]*(?:\.[\d_]+)?(?:[eE][-+]?[\d_]+)?/, :number)
    match(/(?:@@?|\$)\w+/, :variable)
    match "::", :operator
    match(/:[A-Za-z_]\w*[!?=]?|[A-Za-z_]\w*[!?]?:(?!:)/, :symbol)
    words(/(?<=def )[A-Za-z_]\w*[!?=]?/, default: :function, keyword: %w[self])
    match(/(?<=\.)[a-z_]\w*(?:\?|!(?!=))?/, :function)
    words(/[A-Z]\w*/, default: :constant, keyword: %w[BEGIN END])
    words(/[a-z_]\w*[!?]?(?=\()/, default: :function, keyword: %w[if unless while until return yield super defined?])
    words(/[a-z_]\w*(?:\?|!(?!=))?/,
      keyword: %w[alias and begin break case class def defined? do else elsif end ensure for if in
                  module next not or redo rescue retry return self super then undef unless until when while yield],
      function: %w[puts print printf p raise require require_relative include extend attr_reader attr_writer attr_accessor],
      constant: %w[true false nil __FILE__ __LINE__ __ENCODING__])
    match(/[-+*%=!<>&|^~?]+|\/=?/, :operator)
    match(/[{}()\[\];,.:]/, :punctuation)
  end
end
