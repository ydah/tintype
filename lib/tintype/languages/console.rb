# frozen_string_literal: true

Tintype.language :console do
  token :prompt, like: :comment
  token :output, like: :comment

  state :root do
    enter(/^[$%#>] /, :prompt, :command)
    match(/[^\n]+/, :output)
  end

  state :command do
    leave "\n"
    include :shell
  end
end
