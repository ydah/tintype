# frozen_string_literal: true

require "rake/testtask"

Rake::TestTask.new do |test|
  test.pattern = "test/**/*_test.rb"
  test.warning = true
end

task default: :test

desc "Regenerate language and theme samples"
task :samples do
  require_relative "lib/tintype"

  mkdir_p "samples"
  { c: "example.c", lrama: "calc.y", shell: "example.sh", console: "example.console", text: "example.txt" }.each do |lang, file|
    source = File.binread("test/fixtures/#{file}")
    File.write("samples/#{lang}.svg", Tintype.svg(source, lang:, title: file))
  end
  source = File.binread("test/fixtures/example.console")
  Tintype::THEME_NAMES.each do |theme|
    File.write("samples/#{theme}.svg", Tintype.svg(source, lang: :console, theme:, title: theme.to_s))
  end
end
