# frozen_string_literal: true

require "test_helper"
require "yaml"

class LocaleKeysTest < Minitest::Test
  def test_english_and_french_have_the_same_keys
    english = locale_tree("en")
    french = locale_tree("fr")

    assert_equal flatten_keys(english), flatten_keys(french)
    flatten_keys(english).each do |key|
      english_value = dig_key(english, key)
      french_value = dig_key(french, key)
      refute_empty english_value
      refute_empty french_value
      next if interpolation_only?(english_value)

      refute_equal english_value, french_value, key
    end
  end

  private

  def locale_tree(locale)
    path = File.expand_path("../config/locales/#{locale}.yml", __dir__)
    YAML.load_file(path).fetch(locale)
  end

  def flatten_keys(tree, prefix = nil)
    return [prefix] unless tree.is_a?(Hash)

    tree.keys.sort.flat_map { |key| flatten_keys(tree.fetch(key), [prefix, key].compact.join(".")) }
  end

  def dig_key(tree, key)
    key.split(".").reduce(tree) { |node, part| node.fetch(part) }
  end

  # A heading such as "%{label} — %{status}" has no words to translate.
  def interpolation_only?(value)
    value.gsub(/%\{[^}]+\}/, "").match?(/\A[\s\p{P}]*\z/)
  end
end
