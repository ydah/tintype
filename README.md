# Tintype

Turn code and shell sessions into syntax-highlighted SVGs. Paste a single line of HTML into a blog post, or save an SVG for a README.

[Try the demo](https://ydah.github.io/tintype/) · [Guides](https://ydah.github.io/tintype/docs/) · [Reference](https://ydah.github.io/tintype/reference/) · [Examples](https://ydah.github.io/tintype/gallery/)

![A console session with commands, options, comments, and output](samples/console.svg)

## Installation

Use Ruby 3.3 or later. From a checkout of this repository, build and install the gem locally.

```sh
gem build tintype.gemspec
gem install --local tintype-0.1.0.gem
```

Tintype uses Ruby's built-in `strscan` and has no runtime gem dependencies.

## Quick start

```sh
printf '$ echo hello\nhello\n' | tintype -l console - > session.html
tintype test/fixtures/calc.y -t dracula -o calc.svg
```

Paste the contents of `session.html` into a page that accepts inline SVG. The wrapper scrolls horizontally on small screens. On GitHub, commit the SVG and link to it with `![Grammar](calc.svg)`.

| Language | Aliases | Use for |
| --- | --- | --- |
| [lrama](samples/lrama.svg) | y, yacc, bison | Grammars with embedded C actions |
| [c](samples/c.svg) | h | C source and headers |
| [cpp](samples/cpp.svg) | cc, cxx, hpp, hh, hxx | C++ source and headers |
| [ruby](samples/ruby.svg) | rb, rbw, rake, gemspec, ru | Ruby scripts and libraries |
| [python](samples/python.svg) | py, pyw, pyi | Python source and type stubs |
| [perl](samples/perl.svg) | pl, pm, t | Perl scripts, modules, and tests |
| [ocaml](samples/ocaml.svg) | ml, mli | OCaml implementations and interfaces |
| [shell](samples/shell.svg) | sh, bash, zsh | Scripts and commands |
| [console](samples/console.svg) | | Commands starting with `$ `, `% `, `# `, or `> ` and their output |
| [text](samples/text.svg) | | Plain text |

Use `-l cpp` for C++ headers ending in `.h` and `-l ruby` for files such as `Gemfile`. In Ruby, pass `lang: :cpp` or `lang: :ruby`.

Tintype uses lexical rules. Ruby and Python string interpolation keeps the string color. Ruby and Perl use the surrounding text to distinguish regular expressions from division.

## Add a language

Save this definition as `tiny.rb`. Each state tries its rules in order. The first match wins. Unmatched characters keep the default text color.

```ruby
Tintype.language :tiny, aliases: [:toy] do
  token :action, like: :function

  state :root do
    line "#", :comment
    span '"', '"', :string, escape: "\\"
    match(/\d+/, :number)
    words(/[a-z]+/, keyword: %w[if end], action: %w[print])
  end
end
```

```sh
printf 'print "hello" # greeting\n' > hello.toy
tintype check ./tiny.rb
tintype -r ./tiny.rb hello.toy -o hello.svg
```

Use `enter "{", :punctuation, :body` to push a new state. In `state :body`, use `leave "}", :punctuation` to return, or `leave before: "\n"` to return without consuming the newline. Use `include :c` to insert C rules and token declarations at that point. See the [Lrama definition](lib/tintype/languages/lrama.rb) for nested actions.

## Add a theme

Choose a built-in theme to preview its colors.

[github_dark](samples/github_dark.svg) · [github_light](samples/github_light.svg) · [one_dark](samples/one_dark.svg) · [dracula](samples/dracula.svg) · [solarized_light](samples/solarized_light.svg) · [solarized_dark](samples/solarized_dark.svg) · [catppuccin_mocha](samples/catppuccin_mocha.svg)

Save this as `my_blog.rb`. The theme inherits any settings you omit.

```ruby
Tintype.theme :my_blog, extends: :github_dark do
  canvas background: "#101418", border: "#2a313a"
  frame radius: 4, padding: 20, chrome: :dots
  font size: 15, line_height: 1.6
  style :keyword, "#ff9e64", bold: true
  style :comment, "#7a8490", italic: true
  style :nonterminal, "#7dcfff"
end
```

```sh
tintype -r ./my_blog.rb -t my_blog test/fixtures/calc.y -o blog.svg
```

Definitions run as Ruby code. Load only files you trust. Tintype treats the input you highlight as text.

Tintype first checks registered definitions, including files loaded with `-r`. It then looks under `~/.config/tintype/` or `$XDG_CONFIG_HOME/tintype/`, followed by Ruby's load path. Put `themes/my_blog.rb` or `languages/tiny.rb` in the config directory to load it by name. To share a definition in a gem, put the file under `lib/tintype/` with the same subdirectory and name.

## CLI

```sh
tintype list
tintype check lrama console
tintype test/fixtures/calc.y --title calc.y -n --highlight 2,4-6 -o grammar.html
tintype test/fixtures/*.y test/fixtures/*.c -f svg -o out/
```

| Option | Effect |
| --- | --- |
| `-l`, `--lang NAME` | Override the file extension. Standard input (`-`) and extensionless files default to `text`. |
| `-t`, `--theme NAME` | Choose a theme. The default is `github_dark`. |
| `-o`, `--output PATH` | Write a file, or a directory for multiple inputs. Standard output separates fragments with a blank line. |
| `-f`, `--format NAME` | Choose `html` or `svg`. A single output path ending in `.svg` selects SVG. Otherwise the default is HTML. |
| `-r`, `--require FILE` | Load a Ruby definition. Repeat for multiple files. |
| `-n`, `--line-numbers` | Show line numbers. |
| `--title TEXT` | Display a title. |
| `--highlight LINES` | Highlight one-based lines or ranges such as `2,4-6`. |
| `--tab-width N` | Set tab stops every N columns. The default is 8. |
| `-h`, `--help` | Show usage. |
| `-v`, `--version` | Print the version. |

`check` validates definitions and warns when Ruby cannot guarantee linear matching time. The result can vary by Ruby version. The CLI exits with 0 on success, 1 for a conversion or definition error, and 2 for invalid arguments.

## Ruby API

```ruby
require "tintype"

source = File.binread("test/fixtures/calc.y")
svg = Tintype.svg(source, lang: :lrama, theme: :github_dark, title: "calc.y")
html = Tintype.html("$ echo hello\nhello", lang: :console, line_numbers: true,
                    highlight: [1], tab_width: 4)
```

Both methods return a string. Pass a theme name or the object returned by `Tintype.theme`. The options match the CLI. For `highlight:`, pass an array of line numbers and ranges, such as `[2, 4..6]`.

Tintype normalizes UTF-8, expands tabs, and strips ANSI sequences. Browsers may drop line breaks when copying SVG text. Include a plain code block if readers need to copy and run the example.
