# frozen_string_literal: true

module Tintype
  class Registry
    NAME = /\A[a-z][a-z0-9_]*\z/

    def initialize(directory, error, builtins)
      @directory = directory
      @error = error
      @builtins = builtins
      @aliases = {}
      @registered = {}
      builtins.each { |name, names| names.each { |key| @aliases[key] = name } }
    end

    attr_reader :registered

    def register(name, definition, aliases = [])
      key = validate(name)
      keys = aliases.map { |a| validate(a) }
      @aliases.delete_if { |_, target| target == key }
      keys.each { |a| @aliases[a] = key }
      @registered[key] = definition
    end

    def fetch(name)
      key = validate(name)
      return @registered[key] if @registered.key?(key)

      key = @aliases.fetch(key, key)
      @registered.fetch(key) do
        file = File.join(config_dir, "#{key}.rb")
        path = File.file?(file) ? file : "tintype/#{@directory}/#{key}"
        begin
          require path
        rescue LoadError => e
          raise unless e.path == path
          unknown(name)
        end
        @registered.fetch(key) { unknown(name) }
      end
    end

    def names
      local = Dir.glob("*.rb", base: config_dir).map { |path| File.basename(path, ".rb") }
      (@builtins.keys | @registered.keys | local.grep(NAME).map(&:to_sym)).sort
    end

    private

    def config_dir
      base = ENV["XDG_CONFIG_HOME"]
      base = File.expand_path("~/.config") unless base && File.absolute_path?(base)
      File.join(base, "tintype", @directory)
    end

    def validate(name)
      unknown(name) unless NAME.match?(name.to_s)
      name.to_sym
    end

    def unknown(name)
      raise @error, "unknown #{@directory.chop} #{name.inspect} (available: #{names.join(', ')})"
    end
  end

  LANGUAGE_ALIASES = {
    c: %i[h],
    console: [],
    cpp: %i[cc cxx hpp hh hxx],
    lrama: %i[bison yacc y],
    ocaml: %i[ml mli],
    perl: %i[pl pm t],
    python: %i[py pyw pyi],
    ruby: %i[rb rbw rake gemspec ru],
    shell: %i[sh bash zsh],
    text: []
  }.freeze
  LANGUAGES = Registry.new("languages", UnknownLanguage, LANGUAGE_ALIASES)
  THEME_NAMES = %i[github_light github_dark one_dark dracula solarized_light solarized_dark catppuccin_mocha].freeze
  THEMES = Registry.new("themes", UnknownTheme, THEME_NAMES.to_h { |name| [name, []] })
end
