# frozen_string_literal: true

Tintype.language :lrama, aliases: %i[bison yacc y] do
  token :nonterminal, like: :function
  token :terminal, like: :constant
  token :semantic_value, like: :variable
  token :tag, like: :type

  state :root do
    span "/*", "*/", :comment
    line "//", :comment
    enter "%{", :keyword, :prologue
    enter "{", :punctuation, :action
    match "%%", :keyword
    match(/%[a-z][-a-z]*/, :keyword)
    match(/<[A-Za-z_][\w.>-]*>/, :tag)
    span "'", "'", :string, escape: "\\"
    span '"', '"', :string, escape: "\\"
    match(/\d+/, :number)
    match(/[a-z_][\w.]*(?=\s*(?:\[\w+\]\s*)?:)/, :nonterminal)
    match(/(?<=%rule )[a-z_]\w*/, :nonterminal)
    match(/[A-Z][A-Z0-9_]*\b/, :terminal)
    match(/[A-Za-z_.][\w.]*/, :text)
    match(/[:|;,()\[\]?+*]/, :punctuation)
  end

  state :prologue do
    leave "%}", :keyword
    include :c
  end

  state :action do
    enter "{", :punctuation, :action
    leave "}", :punctuation
    match(/[$@](?:<[\w.>-]+>)?(?:\$|\d+|[A-Za-z_]\w*|\[\w+\])/, :semantic_value)
    include :c
  end
end
