# encoding: utf-8
# frozen_string_literal: true

module Drawght

module HashExtensions
  refine Hash do
    import_methods Transliterator

    def deep_stringify_keys!
      deep_transform_keys! { |key| key.to_s }

      self
    end

    def deep_transliterate_keys!
      deep_transform_keys! { |key| transliterate key.to_s }

      self
    end

    def deep_parameterize_keys!
      deep_transform_keys! { |key| parameterize key.to_s }
    end

    def deep_transform_keys! &block
      transform_keys! do |key|
        case value = fetch(key)
        when Hash then value.deep_transform_keys! &block
        when Array then
          value.map! do |item|
            (item.is_a? Hash) ? (item.deep_transform_keys! &block) : item
          end
        end

        block.yield key
      end

      self
    end
  end
end

class Compiler
  using HashExtensions

  include Parser
  include Tracker

  attr_reader :template, :dataset, :result

  def initialize template
    @template = template
    @result = template.dup
  end

  def dataset_from dataset, keys_convertion: nil
    return if dataset.nil?

    @dataset = convert_dataset_keys_from dataset, keys_convertion

    self
  end

  def compile
    return result if dataset.nil?

    convert
    result

    self
  end

  private

  def convert_dataset_keys_from dataset, keys_convertion = nil
    case keys_convertion
    when :parameterization
      dataset.deep_parameterize_keys!
    when :transliteration
      dataset.deep_transliterate_keys!
    else
      dataset.deep_stringify_keys!
    end
  end

  def convert
    lines = template.lines.map do |line|
      next line unless has_placeholders? line

      mapping_placeholders_from line

      newline = convert_structural_placeholders_from line

      convert_sequential_placeholders_from newline
    end

    result.replace lines.join
  end

  def convert_structural_placeholders_from string
    structural_placeholders.reduce string.dup do |template, expression|
      matter = pathing dataset, *pathkeys_from(expression)

      converted = [matter].flatten.map do |value|
        template.dup.gsub! pathize(expression), value.to_s
      end

      template.replace converted.join
    end
  end

  def convert_sequential_placeholders_from string
    sequential_placeholders.reduce string.dup do |template, (attribute, mappings)|
      matter = pathing dataset, *pathkeys_from(attribute)

      converted = matter.map do |values|
        mappings.inject template.dup do |partial, (expression, key)|
          value = pathing(values, *pathkeys_from(key)) || key
          partial.dup.gsub! pathize(expression), value.to_s
        end
      end

      template.replace converted.join
    end
  end
end

end
