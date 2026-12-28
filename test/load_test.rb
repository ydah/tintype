# frozen_string_literal: true

require "test/unit"

class LoadTest < Test::Unit::TestCase
  def test_runtime_dependencies
    script = <<~'CODE'
      before = $LOADED_FEATURES.dup
      require "tintype"
      puts ($LOADED_FEATURES - before).reject { |path| path.match?(%r{/(?:tintype(?:/.*|\.rb)|strscan\.\w+)\z}) }
    CODE
    extra = IO.popen([RbConfig.ruby, "-Ilib", "-e", script], &:read)
    assert_predicate $?, :success?
    assert_empty extra
  end
end
