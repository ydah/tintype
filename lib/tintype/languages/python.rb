# frozen_string_literal: true

Tintype.language :python, aliases: %i[py pyw pyi] do
  state :root do
    line "#", :comment
    ['"""', "'''", '"', "'"].each do |quote|
      match(/(?:[rR][bBfFtT]|[bBfFtT][rR]|[rRuUbBfFtT])?#{quote}(?:\\(?:.|\z)|(?!\\).)*?(?:#{quote}|\z)/m, :string)
    end
    match(/^[ \t]*@[A-Za-z_][\w.]*/, :attribute)
    match(/0[xX][\h_]+|0[bB][01_]+|0[oO][0-7_]+|(?:\d[\d_]*(?:\.[\d_]*)?|\.\d[\d_]*)(?:[eE][-+]?\d[\d_]*)?[jJ]?/, :number)
    match(/(?<=class )[A-Za-z_]\w*/, :type)
    match(/(?<=def )[A-Za-z_]\w*/, :function)
    keywords = %w[and as assert async await break case class continue def del elif else except
                  finally for from global if import in is lambda match nonlocal not or pass
                  raise return try while with yield]
    types = %w[bool bytes complex dict float frozenset int list object set str tuple type]
    words(/[A-Za-z_]\w*(?=\s*\()/, default: :function, keyword: keywords, type: types)
    words(/[A-Za-z_]\w*/, keyword: keywords, type: types,
      constant: %w[False None True Ellipsis NotImplemented], variable: %w[self cls])
    match(/[-+*\/%=!<>&|^~@:]+/, :operator)
    match(/[{}()\[\];,.]/, :punctuation)
  end
end
