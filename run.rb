#! /bin/env ruby -Ilib:test

# encoding: utf-8

require "yaml"
require "date"
require "erb"
require "pry-byebug"

module Commands
  class << self
    def changelog
      @changelog ||= YAML.safe_load File.read("#{__dir__}/CHANGELOG.yaml"), permitted_classes: [Symbol, Date]
    end

    def release
      @release ||= Release.new **changelog.first.transform_keys(&:to_sym)
    end

    def test file = nil
      require "minitest/autorun"
      require "#{__dir__}/lib/drawght"

      filename_pattern = file || "#{__dir__}/test/*_test.rb"

      Dir.glob filename_pattern do |file|
        load file
      end
    end

    def versioning
      render_template = lambda do |(output, template)|
        renderer = ERB.new template, trim_mode: '-'

        File.write output, renderer.result(release.instance_eval{ binding })
      end

      all_templates.each &render_template
    end

    def tagging
      tag_filename = VERSION_TAG_TEMPLATE.sub ".erb", ""

      puts "#{release.version}\t#{tag_filename}"

      #puts File.read(tag_filename)
    end

    private

    def all_templates
      @templates ||= {}
      @data ||= DATA
        .readlines(__FILE__)
        .join
      template = nil

      @data.each_line do |line|
        matches = line.match /^\[(?<template>.*\S)\]\n$/mi

        if matches
          template = matches[:template]
          @templates[template] = String.new
        else
          @templates[template] += line.encode(Encoding::UTF_8)
        end
      end

      @templates
    end

  end

  Release = Struct.new *changelog.first.keys.map(&:to_sym), keyword_init: true
end

if __FILE__ == $PROGRAM_NAME
  command = ARGV.shift&.to_sym
  Commands.send command, *ARGV if Commands.methods(false).include? command
end

__END__
[lib/drawght/version.rb]
# encoding: utf-8

require "date"

module Drawght
  VERSION = "<%=version%>"
  RELEASE_DATE = "<%=date%>"
  CHANGESET = [
  <%changes.map do |item|-%>
  "<%=item-%>",
  <%end-%>]
end
[doc/tag.txt]
Drawght v<%=version%> (<%=date%>)

<%changes.map do |item|-%>
- <%=item%>
<%end-%>
