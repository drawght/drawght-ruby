# encoding: utf-8
# frozen_string_literal: true

module Drawght
  module Transliterator
    DEFAULT_APPROXIMATIONS = {
      "ß" => "ss", "ẞ" => "SS",
      "æ" => "ae", "Æ" => "AE",
      "œ" => "oe", "Œ" => "OE",
      "ø" => "o",  "Ø" => "O",
      "ό" => "o",  "Ό" => "O",
      "ὀ" => "o",  "Ὀ" => "O",
      "ł" => "l",  "Ł" => "L",
      "đ" => "d",  "Đ" => "D",
      "ð" => "d",  "Ð" => "D",
      "þ" => "th", "Þ" => "TH",
      "κ" => "k",
      "σ" => "s",  "Σ" => "S",
      "μ" => "m",
      "ε" => "e"
    }.freeze

    def transliterate string, replacements: {}
      transliteration_replacements replacements
      string.dup.unicode_normalize(:nfkd).tap do |normalize|
        normalize.gsub! /\p{Mn}/, ''
        normalize.gsub! approximations_pattern, approximations
      end
    end

    def transliteration_replacements hash
      approximations.update hash
    end

    def parameterize string, default_replacement: ""
      transliterate(string).tap do |transliterated|
        transliterated.downcase!
        transliterated.gsub! /[^a-z0-9\.]+/, "-"
        transliterated.gsub! /\A-+|-+\z|\.$/, ""
        transliterated.gsub! /[^\x00-\x7F]|-\.|\.-/, default_replacement
      end
    end

    private

    def approximations
      @approximations ||= DEFAULT_APPROXIMATIONS.dup
    end

    def approximations_pattern
      Regexp.union approximations.keys
    end
  end
end
