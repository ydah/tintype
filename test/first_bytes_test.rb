# frozen_string_literal: true

require "test/unit"
require "tintype/first_bytes"

class FirstBytesTest < Test::Unit::TestCase
  HIGH = (128..255).to_a
  ALL = (0..255).to_a

  def assert_bytes(pattern, expected)
    assert_equal expected.uniq.sort, Tintype::FirstBytes.for(pattern).sort, pattern.inspect
  end

  def test_literals_and_escapes
    assert_bytes(/a|b|\+|\(|\||\t|\n|日/, "ab+(|\t\n".bytes + ["日".getbyte(0)])
    assert_bytes(/\d+/, "0123456789".bytes)
    assert_bytes(/\h+/, "0123456789abcdefABCDEF".bytes)
    assert_bytes(/\s+/, " \t\r\n\f\v".bytes)
    assert_bytes(/\w+/, "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_0123456789".bytes + HIGH)
  end

  def test_character_classes
    assert_bytes(/[a-c\[\]\d-]/, "abc[]0123456789-".bytes)
    assert_bytes(/[^\s"'$|&;<>()\\]+/, ALL - " \t\r\n\f\v\"'$|&;<>()\\".bytes)
    assert_bytes(/[\w.]/, "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_0123456789.".bytes + HIGH)
  end

  def test_alternatives_and_nullable_prefixes
    assert_bytes(/(a|bc)?(?:d|e*)f|gh/, "abdefg".bytes)
    assert_bytes(/(?:a?|b)+c/, "abc".bytes)
    assert_bytes(/a{0,2}b{,4}c{1,3}z/, "abc".bytes)
    assert_bytes(/a{2}?b/, "ab".bytes)
    assert_bytes(/a*?b++c/, "ab".bytes)
    assert_bytes(/(a|)z/, "az".bytes)
    assert_bytes(/^([\t ]*#|\/\*)/, " \t#/".bytes)
  end

  def test_anchors_and_assertions
    assert_bytes(/\A\b(?=a|b)(?!c)[ab]\z/, "ab".bytes)
    assert_bytes(/(?<=%rule )(?<!_)abc$|^xyz/, "ax".bytes)
    assert_bytes(/(?=\n)/, ALL)
  end

  def test_unknown_syntax_keeps_every_candidate
    [/abc/i, /a b/x, /\p{Lu}/, /[[:alpha:]]/, /[a-z&&[^b]]/, /(?i:a)/, /(a)\1/, /a|\x62/, /[\u{4e00}]/, /[\S]/].each do |pattern|
      assert_bytes(pattern, ALL)
    end
  end
end
