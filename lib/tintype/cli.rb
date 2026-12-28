# frozen_string_literal: true

module Tintype
  module CLI
    class UsageError < Error; end

    HELP = <<~TEXT
      Usage: tintype [options] FILE...  (use - for standard input)
             tintype check LANGUAGE|FILE.rb ...
             tintype list

        -l, --lang NAME        Language (default: file extension or text)
        -t, --theme NAME       Theme (default: github_dark)
        -o, --output PATH      File or directory (default: standard output)
        -f, --format FORMAT    html or svg (default: output extension or html)
        -r, --require FILE     Load a trusted Ruby definition (repeatable)
        -n, --line-numbers     Show line numbers
            --title TEXT       Display a title above the code
            --highlight LINES  Highlight lines, for example 2,4-6
            --tab-width WIDTH  Spaces per tab stop (default: 8)
        -h, --help             Print this help
        -v, --version          Print the version
    TEXT

    module_function

    def run(args)
      command = args.shift if %w[check list].include?(args.first)
      files = []
      options = {}
      while (arg = args.shift)
        case arg
        when "-h", "--help"
          puts HELP
          return 0
        when "-v", "--version"
          puts VERSION
          return 0
        when "-l", "--lang" then language = value(args, arg)
        when "-t", "--theme" then options[:theme] = value(args, arg)
        when "-o", "--output" then output = value(args, arg)
        when "-f", "--format" then format = value(args, arg)
        when "-r", "--require" then require File.expand_path(value(args, arg))
        when "-n", "--line-numbers" then options[:line_numbers] = true
        when "--title" then options[:title] = value(args, arg)
        when "--highlight" then options[:highlight] = highlights(value(args, arg))
        when "--tab-width"
          width = value(args, arg)
          raise UsageError, "expected a positive tab width" unless width.match?(/\A[1-9]\d*\z/)
          options[:tab_width] = width.to_i
        when "--"
          files.concat(args)
          break
        when "-", /\A[^-]/ then files << arg
        else raise UsageError, "unknown option #{arg}"
        end
      end

      case command
      when "list"
        raise UsageError, "list takes no files" unless files.empty?
        puts "Languages: #{LANGUAGES.names.join(', ')}", "Themes: #{THEMES.names.join(', ')}"
      when "check"
        raise UsageError, "expected a language or definition file" if files.empty?
        require_relative "checker"
        Checker.check(files)
      else
        raise UsageError, "expected an input file or - (see --help)" if files.empty?
        convert(files, language, output, format, options)
      end
      0
    rescue StandardError, LoadError, SyntaxError => e
      warn "tintype: #{e.message.lines.first.to_s.strip}"
      e.is_a?(UsageError) ? 2 : 1
    end

    def value(args, flag)
      args.shift || raise(UsageError, "missing value for #{flag}")
    end

    def highlights(spec)
      raise UsageError, "expected line numbers such as 2,4-6" if spec.empty?
      spec.split(",", -1).map do |part|
        match = /\A([1-9]\d*)(?:-([1-9]\d*))?\z/.match(part)
        raise UsageError, "invalid line number #{part.inspect}" unless match
        first = match[1].to_i
        next first unless match[2]

        last = match[2].to_i
        raise UsageError, "invalid range #{part}" if first > last
        first..last
      end
    end

    def convert(files, language, output, format, options)
      directory = output && (files.size > 1 || output.end_with?("/") || File.directory?(output))
      format ||= !directory && output&.end_with?(".svg") ? "svg" : "html"
      raise UsageError, "expected format html or svg" unless %w[html svg].include?(format)

      if directory && !File.directory?(output)
        raise UsageError, "expected an output directory" if File.exist?(output)
        Dir.mkdir(output)
      end
      if output
        targets = files.map { |file| directory ? File.join(output, "#{File.basename(file, '.*')}.#{format}") : output }
        check_outputs(files, targets)
      end

      files.each_with_index do |file, i|
        source = file == "-" ? $stdin.binmode.read : File.binread(file)
        ext = File.extname(file).delete_prefix(".")
        lang = language || (ext.empty? ? :text : ext)
        result = Tintype.public_send(format, source, lang:, **options)
        if output
          File.binwrite(targets[i], result)
        else
          $stdout.write("\n\n") unless i.zero?
          $stdout.write(result)
        end
      end
    end

    def check_outputs(files, targets)
      used = {}
      files.each do |file|
        next if file == "-"
        stat = File.stat(file)
        used[[stat.dev, stat.ino]] = true
      end
      targets.each do |target|
        key = target
        if File.exist?(target)
          stat = File.stat(target)
          key = [stat.dev, stat.ino]
        end
        raise UsageError, "output would overwrite an input or another output: #{target}" if used[key]
        used[key] = true
      end
    end
  end
end
