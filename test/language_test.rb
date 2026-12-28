# frozen_string_literal: true

require "test/unit"
require "tintype"

class LanguageTest < Test::Unit::TestCase
  def test_missing_root
    assert_definition_error(__LINE__ + 1, /root/) do
      Tintype.language(:missing_root) { state(:other) {} }.root
    end
  end

  def test_unknown_destination
    assert_definition_error(__LINE__ + 2, /missing/) do
      Tintype.language :bad_enter do
        state(:root) { enter "(", :missing }
      end.root
    end
  end

  def test_empty_pattern
    assert_definition_error(__LINE__ + 2, /empty/) do
      Tintype.language :empty_pattern do
        state(:root) { match(/a*/) }
      end
    end
  end

  def test_rejects_patterns_incompatible_with_utf8
    assert_definition_error(__LINE__ + 2, /UTF-8/) do
      Tintype.language :binary do
        state(:root) { match(/[\x80-\xff]+/n, :string) }
      end
    end
  end

  def test_include_cycle
    first = Tintype.language :first_cycle do
      state(:root) { include :second_cycle }
    end
    line = __LINE__ + 2
    Tintype.language :second_cycle do
      state(:root) { include :first_cycle }
    end
    assert_definition_error(line, /include/) { first.root }
  end

  def test_circular_tokens
    assert_definition_error(__LINE__ + 2, /loop_a/) do
      Tintype.language :circular do
        token :loop_a, like: :loop_b
        token :loop_b, like: :loop_a
        state(:root) {}
      end.root
    end
  end

  def test_cannot_redirect_a_standard_token
    assert_definition_error(__LINE__ + 2, /keyword/) do
      Tintype.language :redirect do
        token :keyword, like: :error
        state(:root) {}
      end.root
    end
  end

  def test_unknown_token
    assert_definition_error(__LINE__ + 2, /unknown/) do
      Tintype.language :bad_token do
        token :custom, like: :unknown
        state(:root) {}
      end.root
    end
  end

  def test_late_include_preserves_state_owner_and_local_overrides
    outer = Tintype.language :outer do
      token :tag, like: :type
      state(:root) { include :inner, :tags }
      state(:body) { match "x", :error }
    end
    Tintype.language :inner do
      token :tag, like: :keyword
      token :label, like: :tag
      state(:root) {}
      state(:tags) { enter "[", :tag, :body }
      state(:body) do
        match "x", :label
        leave "]"
      end
    end

    assert_same outer.root, outer.root
    assert_equal({tag: :type, label: :tag}, outer.tokens)
    assert_equal [:tag, 1, :label, 2, :text, 3], Tintype::Lexer.tokenize("[x]", outer.root)
  end

  def test_span_matches_escaped_delimiters_and_incomplete_input
    language = Tintype.language :quotes do
      state(:root) do
        span '"', '"', :string, escape: "\\"
        span "/*", "*/", :comment
      end
    end
    language.root.rules.each { |rule| assert Regexp.linear_time?(rule.pattern) }
    assert_equal [:string, 5, :comment, 9, :string, 12],
      Tintype::Lexer.tokenize("\"a\\\"\"/**/\"a\\", language.root)
    assert_equal [:comment, 6], Tintype::Lexer.tokenize("/*\nあ", language.root)
  end

  private

  def assert_definition_error(line, message, &block)
    error = assert_raise(Tintype::DefinitionError, &block)
    assert_include error.message, "#{__FILE__}:#{line}"
    assert_match message, error.message
  end
end
