# frozen_string_literal: true

Tintype.language :cpp, aliases: %i[cc cxx hpp hh hxx] do
  state :root do
    span 'R"(', ')"', :string
    match(/(?:0[bB][01']+|0[xX][\h']+|\d[\d']*(?:\.[\d']*)?(?:[eE][-+]?\d+)?)[uUlLfF]*/, :number)
    match(/nullptr\b/, :constant)
    match(/(?:auto|char8_t|char16_t|char32_t|wchar_t|decltype)\b/, :type)
    keywords = %w[alignas alignof and and_eq asm bitand bitor catch class compl concept consteval
                  constexpr constinit const_cast co_await co_return co_yield delete dynamic_cast
                  explicit export final friend import module mutable namespace new noexcept not
                  not_eq operator or or_eq override private protected public reinterpret_cast
                  requires static_assert static_cast template this thread_local throw try typeid
                  typename using virtual xor xor_eq]
    match(/(?:#{keywords.join("|")})\b/, :keyword)
    match(/[A-Za-z_]\w*(?=<[^<>\n]+>\s*\()/, :function)
    match("::", :operator)
    include :c
  end
end
