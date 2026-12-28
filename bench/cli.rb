# frozen_string_literal: true

require "tintype"

file = "test/fixtures/calc.y"
expected = Tintype.html(File.binread(file), lang: :lrama)
commands = { ruby: ["-e", "1"], cli: ["-Ilib", "exe/tintype", file] }
samples = commands.transform_values { [] }
puts RUBY_DESCRIPTION
25.times do |i|
  commands.keys.rotate(i).each do |name|
    start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    output = IO.popen([RbConfig.ruby, *commands[name]], &:read)
    samples[name] << (Process.clock_gettime(Process::CLOCK_MONOTONIC) - start) * 1000
    abort "Failed #{name}" unless $?.success? && output == (name == :cli ? expected : "")
  end
end
samples.each do |name, times|
  times.sort!
  printf "%s min/median/max: %.3f / %.3f / %.3f ms\n", name, times.first, times[12], times.last
end
printf "CLI overhead: %+.3f ms\n", samples[:cli].first - samples[:ruby].first
