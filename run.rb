#! /bin/env ruby -Ilib:test

# encoding: utf-8

require "yaml"
require "date"
require "erb"
require "pry-byebug"
require_relative "#{__dir__}/lib/drawght"

module Commands
  def self.changelog
    @changelog ||= YAML.safe_load File.read("#{__dir__}/CHANGELOG.yaml"), permitted_classes: [Symbol, Date]
  end

  def self.release
    @release ||= Release.new **changelog.first.transform_keys(&:to_sym)
  end

  def self.test file = nil
    require "minitest/autorun"

    filename_pattern = file || "#{__dir__}/test/*_test.rb"

    Dir.glob filename_pattern do |file|
      load file
    end
  end

  def self.versioning filename = nil
    templates = [
      "#{__dir__}/lib/drawght/version.rb.erb",
      "#{__dir__}/doc/tag.txt.erb",
    ]

    render_template = lambda do |template|
      versioning = filename || template.sub(".erb", "")
      templating = File.read template
      renderer = ERB.new templating, trim_mode: '-'

      File.write versioning, renderer.result(release.instance_eval{ binding })
    end

    templates.each &render_template
  end

  Release = Struct.new *changelog.first.keys.map(&:to_sym), keyword_init: true
end

if __FILE__ == $PROGRAM_NAME
  command = ARGV.shift&.to_sym
  Commands.send command, *ARGV if Commands.methods(false).include? command
end
