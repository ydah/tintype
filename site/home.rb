# frozen_string_literal: true

def home(sources)
  snippets = LANGUAGES.keys.map do |lang|
    file = LANGUAGE_FIXTURES.fetch(lang)
    source = sources.fetch(lang).chomp.encode("UTF-8", xml: :text)
    %(<pre data-lang="#{lang}" data-file="#{file}"#{' hidden' unless lang == :ruby}><code>#{source}</code></pre>)
  end.join
  <<~HTML
    <div class="intro">
      <h1>Code to SVG<span>.</span></h1>
      <p>Highlight code and shell sessions with a Ruby gem. <br>Save an SVG for your README or copy HTML for your blog.</p>
      <div class="actions">
        <a href="./docs/">Get started <span aria-hidden="true">→</span></a>
        <a href="./reference/">Reference manual</a>
      </div>
    </div>

    <section id="demo" aria-label="Code and SVG preview">
      <div class="source">
        <div class="toolbar">
          <label class="picker" hidden>
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m7 7-5 5 5 5m10-10 5 5-5 5M14 4l-4 16"/></svg>
            <select aria-label="Language" id="language">#{options(LANGUAGES)}</select>
          </label>
          <a id="file" href="#{REPO}/blob/main/test/fixtures/example.rb">example.rb ↗</a>
        </div>
        <div class="snippets">#{snippets}</div>
      </div>
      <div class="preview">
        <div class="toolbar">
          <label class="picker" hidden>
            <span class="swatch" aria-hidden="true"></span>
            <select aria-label="Theme" id="theme">#{options(THEMES)}</select>
          </label>
          <div class="tools">
            <button id="copy" hidden>
              <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="8" y="8" width="13" height="13" rx="2"/><path d="M15 5V4a1 1 0 0 0-1-1H5a2 2 0 0 0-2 2v9a1 1 0 0 0 1 1h1"/></svg>
              <span aria-live="polite">Copy HTML</span>
            </button>
            <a id="download" download href="./examples/ruby-github_dark.svg">
              <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3v12m-5-5 5 5 5-5M4 16v4h16v-4"/></svg>
              Save SVG
            </a>
          </div>
        </div>
        <div class="stage"><img id="image" src="./examples/ruby-github_dark.svg" alt="Ruby in GitHub Dark"></div>
      </div>
      <label id="manual-copy" hidden>Copy this HTML fragment<textarea readonly rows="3"></textarea></label>
    </section>

    <div class="start">
      <section>
        <h2>Quick start</h2>
        <p>Build the gem with Ruby 3.3 or later.</p>
        <pre><code>git clone https://github.com/ydah/tintype.git
    cd tintype
    gem build tintype.gemspec --output tintype.gem
    gem install --local tintype.gem
    tintype test/fixtures/example.rb -o progress.svg</code></pre>
      </section>
      <section>
        <h2>Guides</h2>
        <a href="./docs/#first-image">Make your first SVG</a>
        <a href="./docs/#embed">Embed a shell session</a>
        <a href="./docs/#languages">Add a language</a>
        <a href="./docs/#themes">Customize a theme</a>
        <a href="./reference/#api">Use the Ruby API</a>
      </section>
    </div>
  HTML
end
