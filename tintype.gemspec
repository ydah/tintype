# frozen_string_literal: true

require_relative "lib/tintype/version"

Gem::Specification.new do |spec|
  spec.name = "tintype"
  spec.version = Tintype::VERSION
  spec.authors = ["Yudai Takada"]
  spec.email = ["t.yudai92@gmail.com"]

  spec.summary = "Highlight source code and shell sessions as inline SVG or HTML"
  spec.homepage = "https://github.com/ydah/tintype"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.3"
  spec.metadata["rubygems_mfa_required"] = "true"
  spec.metadata["source_code_uri"] = spec.homepage

  spec.files = Dir["lib/**/*.rb", "exe/*", "README.md", "LICENSE.txt"]
  spec.bindir = "exe"
  spec.executables = Dir.children("exe") if Dir.exist?("exe")
end
