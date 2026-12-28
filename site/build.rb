# frozen_string_literal: true

require "tintype"
require_relative "../test/support/language_fixtures"
require_relative "home"

OUT = File.expand_path(ARGV.fetch(0, "_site"))
REPO = "https://github.com/ydah/tintype"
PAGES = { docs: "Guides", reference: "Reference", gallery: "Examples" }.freeze
LANGUAGES = {
  ruby: "Ruby", python: "Python", perl: "Perl", c: "C", cpp: "C++", ocaml: "OCaml",
  lrama: "Lrama", shell: "Shell", console: "Console", text: "Plain text"
}.freeze
THEMES = {
  github_dark: "GitHub Dark", github_light: "GitHub Light", one_dark: "One Dark",
  dracula: "Dracula", solarized_light: "Solarized Light", solarized_dark: "Solarized Dark",
  catppuccin_mocha: "Catppuccin Mocha"
}.freeze

abort "Update the language picker" unless LANGUAGES.keys.sort == Tintype::LANGUAGE_ALIASES.keys.sort
abort "Update the theme picker" unless THEMES.keys.sort == Tintype::THEME_NAMES.sort

def write(path, content)
  File.binwrite(File.join(OUT, path), content)
end

def options(labels)
  labels.map do |value, label|
    if labels == THEMES
      theme = Tintype::THEMES.fetch(value)
      palette = %i[keyword function string].map { |token| theme.style_for(token).color }
      colors = %( data-colors="#{palette.join(' ')}")
    end
    %(<option value="#{value}"#{colors}>#{label}</option>)
  end.join
end

def gallery
  examples = LANGUAGES.map do |lang, label|
    file = LANGUAGE_FIXTURES.fetch(lang)
    <<~HTML
      <a data-language="#{lang}" href="../?lang=#{lang}&amp;theme=github_dark#demo">
        <div class="stage"><img loading="lazy" src="../examples/#{lang}-github_dark.svg" alt=""></div>
        <h2>#{label}<span>#{file} ↗</span></h2>
      </a>
    HTML
  end.join
  <<~HTML
    <div class="gallery-intro">
      <div><h1>Examples</h1><p>Choose a theme to compare languages. Open an example to see its source and save the SVG.</p></div>
      <label class="picker" hidden>Theme <select id="theme">#{options(THEMES)}</select></label>
    </div>
    <div class="examples">#{examples}</div>
  HTML
end

def page(section, content, docs)
  root = section == :home ? "./" : "../"
  title = PAGES.fetch(section, "Code to SVG")
  nav = PAGES.map do |slug, label|
    current = slug == section ? ' aria-current="page"' : ""
    %(<a href="#{root}#{slug}/"#{current}>#{label}</a>)
  end.join

  sections = {}
  chapters = docs.map do |slug, article|
    sections[slug] = []
    links = article.split(/(?=<h2 )/).drop(1).map do |part|
      id, heading = part.match(/<h2 id="([\w-]+)">([^<]+)<\/h2>/).captures
      href = "#{root}#{slug}/##{id}"
      terms = "#{id} #{part}".gsub(/<[^>]+>/, " ").downcase.split.uniq.join(" ").encode("UTF-8", xml: :attr)
      sections[slug] << %(<a href="#{href}" data-terms=#{terms}>#{heading}<small>#{PAGES.fetch(slug)}</small></a>)
      %(<a href="#{href}">#{heading}</a>)
    end
    %(<strong>#{PAGES.fetch(slug)}</strong>#{links.join})
  end.join
  results = LANGUAGES.map do |key, label|
    terms = Tintype::LANGUAGE_ALIASES.fetch(key).join(" ")
    %(<a href="#{root}?lang=#{key}#demo" data-terms="#{label.downcase} #{key} #{terms}">#{label}<small>Example</small></a>)
  end
  THEMES.each do |key, label|
    results << %(<a href="#{root}gallery/?theme=#{key}" data-terms="#{label.downcase} #{key}">#{label}<small>Theme</small></a>)
  end
  results.concat(sections.fetch(:reference), sections.fetch(:docs))
  if docs.key?(section)
    content = %(<div class="manual"><nav aria-label="Chapters">#{chapters}</nav><article>#{content}</article></div>)
  end
  <<~HTML
    <!doctype html>
    <html lang="en">
    <head>
      <meta charset="utf-8">
      <meta name="viewport" content="width=device-width, initial-scale=1">
      <title>#{title} | Tintype</title>
      <meta name="description" content="Highlight code and shell sessions with Tintype, a Ruby gem for SVG images and inline HTML.">
      <link rel="icon" href="#{root}tintype.svg" type="image/svg+xml">
      <link rel="stylesheet" href="#{root}site.css">
      <script defer src="#{root}site.js"></script>
    </head>
    <body>
      <a class="skip" href="#main">Skip to content</a>
      <header>
        <div class="masthead">
          <a class="brand" aria-label="Tintype home" href="#{root}"><img src="#{root}tintype.svg" width="36" height="36" alt="">Tintype</a>
          <nav aria-label="Project">#{nav}</nav>
          <button id="search" hidden aria-label="Search docs" aria-haspopup="dialog">
            <svg width="18" height="18" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><circle cx="8.5" cy="8.5" r="6.2"/><path d="M13 13l5 5"/></svg>
            <span>Search docs</span><kbd>/</kbd>
          </button>
          <a class="github" href="#{REPO}">GitHub <span aria-hidden="true">↗</span></a>
        </div>
      </header>
      <main id="main" class="#{section}">#{content}</main>
      <footer>
        <span>Tintype #{Tintype::VERSION}</span>
        <a href="#{REPO}">GitHub</a>
        <a href="#{REPO}/blob/main/LICENSE.txt">MIT license</a>
      </footer>
      <dialog aria-label="Search docs">
        <form method="dialog"><input type="search" placeholder="Search docs and examples" aria-label="Search docs and examples" autofocus><button>Close</button></form>
        <nav id="results" aria-label="Results">#{results.join}</nav>
        <p hidden role="status">No matches. Try a language, theme, or CLI option.</p>
      </dialog>
    </body>
    </html>
  HTML
end

Dir.mkdir(OUT) unless Dir.exist?(OUT)
%w[docs reference gallery examples fonts].each do |dir|
  path = File.join(OUT, dir)
  Dir.mkdir(path) unless Dir.exist?(path)
end
Dir.chdir(File.join(__dir__, "public")) do
  Dir["**/*"].each { |file| write(file, File.binread(file)) if File.file?(file) }
end

sources = LANGUAGE_FIXTURES.transform_values { |file| File.read("test/fixtures/#{file}") }
sources.each do |lang, source|
  Tintype::THEME_NAMES.each do |theme|
    write("examples/#{lang}-#{theme}.svg", Tintype.svg(source, lang:, theme:))
    write("examples/#{lang}-#{theme}.html", Tintype.html(source, lang:, theme:))
  end
end
docs = { docs: File.read("#{__dir__}/docs.html"), reference: File.read("#{__dir__}/reference.html") }
docs.each { |slug, article| write("#{slug}/index.html", page(slug, article, docs)) }
write("index.html", page(:home, home(sources), docs))
write("gallery/index.html", page(:gallery, gallery, docs))
