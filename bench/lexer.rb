# frozen_string_literal: true

require "tintype"
require_relative "../test/support/naive_lexer"

input = File.binread(File.join(ENV.fetch("LRAMA_DIR"), "sample/sql.y"))
source = Tintype::Source.normalize(input, 8)
state = Tintype::LANGUAGES.fetch(:lrama).root
puts RUBY_DESCRIPTION, "sql.y: #{input.lines.size} lines, #{input.bytesize} bytes"

jobs = {
  ordered: -> { NaiveLexer.tokenize(source, state) },
  dispatch: -> { Tintype::Lexer.tokenize(source, state) },
  svg: -> { Tintype.svg(input, lang: :lrama) }
}
expected = jobs.transform_values(&:call)
abort "Incomplete scan" unless expected[:dispatch].last == source.bytesize
unless NaiveLexer.coalesce_text(expected[:ordered]) == NaiveLexer.coalesce_text(expected[:dispatch])
  abort "Lexer output differs"
end
abort "Invalid output" unless expected[:svg].start_with?("<svg") && expected[:svg].end_with?("</svg>")
samples = jobs.transform_values { [] }
100.times do |i|
  jobs.keys.rotate(i).each do |name|
    start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    result = jobs[name].call
    samples[name] << (Process.clock_gettime(Process::CLOCK_MONOTONIC) - start) * 1000
    abort "Inconsistent #{name}" unless result == expected[name]
  end
end
samples.each do |name, times|
  times.sort!
  printf "%s min/median/max: %.3f / %.3f / %.3f ms\n", name, times.first, (times[49] + times[50]) / 2, times.last
end
speedup = samples[:ordered].first / samples[:dispatch].first
printf "Lexer speedup: %.2fx\n", speedup
abort "Expected at least 4x speedup" if ENV["CI"] && speedup < 4
