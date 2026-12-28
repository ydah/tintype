# frozen_string_literal: true

Tintype.language :shell, aliases: %i[sh bash zsh] do
  token :command, like: :function
  token :option, like: :attribute

  state :root do
    match(/#[^\n]*/, :comment)
    span '"', '"', :string, escape: "\\"
    span "'", "'", :string
    match(/(?<==)[^\s"'|&;<>]+/, :string)
    match(/[A-Za-z_]\w*(?==)/, :variable)
    match(/\\\n/, :operator)
    match(/\$\w+|\$\{[^}\n]*\}/, :variable)
    match(/[|&;<>()]+/, :operator)
    enter(/[^\s|&;<>()$="'#]+/, :command, :arguments)
  end

  state :arguments do
    leave before: "\n"
    leave(/\|\|?|&&|;|\)/, :operator)
    match(/\\\n/, :operator)
    match(/(?<=\s)#[^\n]*/, :comment)
    match(/(?<=\s)--?[A-Za-z][-\w]*/, :option)
    span '"', '"', :string, escape: "\\"
    span "'", "'", :string
    match(/\$\w+|\$\{[^}\n]*\}/, :variable)
    match(/\d*[<>]+&?\d*|&/, :operator)
    match(/[^\s"'$|&;<>()\\]+/, :text)
  end
end
