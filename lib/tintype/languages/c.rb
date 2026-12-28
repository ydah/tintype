# frozen_string_literal: true

Tintype.language :c, aliases: %i[h] do
  state :root do
    span "/*", "*/", :comment
    line "//", :comment
    span '"', '"', :string, escape: "\\"
    span "'", "'", :string, escape: "\\"
    match(/^[ \t]*#[ \t]*\w+/, :preprocessor)
    match(/0[xX]\h+[uUlL]*|\d+(?:\.\d+)?(?:[eE][-+]?\d+)?[uUlLfF]*/, :number)
    words(/[A-Za-z_]\w*(?=\s*\()/, default: :function,
      keyword: %w[if while for switch return sizeof])
    words(/[A-Za-z_]\w*/,
      keyword: %w[break case const continue default do else enum extern for goto if
                  inline return sizeof static struct switch typedef union volatile while],
      type: %w[bool char double float int long short signed size_t unsigned void],
      constant: %w[NULL true false])
    match(/[-+*%=!<>&|^~?]+|\/=?/, :operator)
    match(/[{}()\[\];,.:]/, :punctuation)
  end
end
