# frozen_string_literal: true

require "tintype"
require_relative "../test/support/language_fixtures"

out = File.expand_path(ARGV.fetch(0, "_site"))
%w[index.html docs/index.html reference/index.html gallery/index.html].each do |page|
  path = File.join(out, page)
  html = File.read(path)
  abort "#{page}: expected English text and examples" if html.match?(/[\p{Hiragana}\p{Katakana}\p{Han}]/)
  html.scan(/(?:href|src)="([^"]+)"/).flatten.each do |url|
    next if url.start_with?("https://")

    target, id = url.split("#", 2)
    target = target.split("?").first
    file = target ? File.expand_path(target, File.dirname(path)) : path
    file = File.join(file, "index.html") if File.directory?(file)
    abort "#{page}: broken link #{url}" unless file.start_with?("#{out}/") && File.file?(file)
    abort "#{page}: missing anchor #{url}" if id && !File.read(file).include?(%(id="#{id}"))
  end
end

LANGUAGE_FIXTURES.each do |lang, file|
  source = File.binread("test/fixtures/#{file}")
  Tintype::THEME_NAMES.each do |theme|
    path = File.join(out, "examples", "#{lang}-#{theme}")
    %i[svg html].each do |format|
      expected = Tintype.public_send(format, source, lang:, theme:)
      abort "Incorrect #{path}.#{format}" unless File.read("#{path}.#{format}") == expected
    end
  end
end
