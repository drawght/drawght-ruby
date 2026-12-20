# encoding: utf-8
# frozen_string_literal: true

module Drawght
  require_relative "drawght/parser"
  require_relative "drawght/tracker"
  require_relative "drawght/transliterator"
  require_relative "drawght/compiler"
  require_relative "drawght/version"

  def self.load_template(template)
    Compiler.new template
  end

  def self.compile(template, dataset, **options)
    load_template(template)
      .dataset_from(dataset, **options)
      .compile
      .result
  end
end
