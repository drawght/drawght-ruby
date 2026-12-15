# encoding: utf-8

describe "drawght compiler" do
  require "date"

  def compile(template, dataset, **options)
    @compiled = compiler(template, dataset, **options).compile
  end

  def compiler(template, dataset, **options)
    Drawght::Compiler.new(template).dataset_from dataset, **options
  end

  attr_reader :compiled

  describe "when compiling" do
    def dataset
      return {
        Name: "Drawght",
        Version: "0.1.0",
        "Release Date" => "2021-07-01",
        "Start-at" => "2021-06-30",
        Changelog: [
          {
            Version: "0.1.0",
            Release: "2021-07-11",
            Summary: "Work in progress!",
            Changes: [
              "Variables",
              "Objects",
              "Lists",
            ]
          }, {
            Version: "0.2.0",
            Release: "2024-08-30",
            Summary: "Tests and tests.",
            Changes: [
              "Tests for variables",
              "Tests for objects",
              "Tests for lists",
            ]
          }
        ],
        Package: {
          Name: "drawght-compiler",
          Version: "0.1.0",
          Release: "2021-07-01"
        },
        Tags: [
          "Text",
          "Parsing",
          "Test",
        ]
      }
    end

    it "converts variables, attributes and items" do
      expections = {
        "{Name} v{Version} ({Release Date}/{Start-at})" => "Drawght v0.1.0 (2021-07-01/2021-06-30)",
        "{Name} - {Package.Name} v{Package.Version} ({Package.Release})" => "Drawght - drawght-compiler v0.1.0 (2021-07-01)",
        "- {Tags}\n" => "- Text\n- Parsing\n- Test\n",
      }

      for (template, expected) in expections
        compile template, dataset
        expect(compiled.result).must_equal expected
      end
    end

    it "converts structural items in a collection" do
      template = <<~end_text.lstrip
        Changelog for {Changelog#1.Version} released in {Changelog#1.Release}.
        Changes:
        - {Changelog#1.Changes}
      end_text
      expection = <<~end_text.lstrip
        Changelog for 0.1.0 released in 2021-07-11.
        Changes:
        - Variables
        - Objects
        - Lists
      end_text

      compile template, dataset

      expect(compiled.result).must_equal expection
    end

    it "converts collection of objects" do
      template = "- [{references:name}]({references:url})\n"
      expected = "- [Mustache](//mustache.github.io)\n- [Handlebars](//handlebarsjs.com)\n"

      compile template, {
        references: [
          { name: "Mustache", url: "//mustache.github.io" },
          { name: "Handlebars", url: "//handlebarsjs.com" },
        ]
      }

      expect(compiled.result).must_equal expected
    end

    it "converts nested collection of objects" do
      template = <<-end_text.lstrip
        - [{references:language.name}]({references:language.url})
      end_text

      compile template, {
        references: [
          {
            language: {
              name: "Mustache",
              url: "//mustache.github.io",
            }
          }, {
            language: {
              name: "Handlebars",
              url: "//handlebarsjs.com",
            }
          }
        ]
      }

      expect(compiled.result).must_equal <<~end_text.lstrip
        - [Mustache](//mustache.github.io)
        - [Handlebars](//handlebarsjs.com)
      end_text
    end

    it "converts dates" do
      today = Date.today
      data = {
        Release: today
      }

      compile "{Release}", data

      expect(compiled.result).must_equal "#{today}"
    end

    it "converts collection length" do
      expect(compile("{Changelog#&}", dataset).result).must_equal dataset[:Changelog].size.to_s
      expect(compile("{Tags#&}", dataset).result).must_equal dataset[:Tags].size.to_s
      expect(compile("{Changelog#1.Changes#&}", dataset).result).must_equal dataset.dig(:Changelog, 0, :Changes).size.to_s
    end
  end

  describe "when compile with transform_keys option" do
    def dataset
      return {
        "Título" => "Drawght",
        "Sub-título" => "Trasmutador",
        "Sumário/Resumo" => "E é só isso",
        "Descrição" => "Um transmutador é basicamente um 'troque isso por aquilo'."
      }
    end

    expected = "# Drawght - Trasmutador: E é só isso\n\n" \
        "Um transmutador é basicamente um 'troque isso por aquilo'."

    it "try converts dataset with field transliterated and raises syntax error" do
      template = "# {Titulo} - {Sub-titulo}: {Sumario/Resumo}\n\n{Descricao}"
      expect { Drawght.compile template, dataset, keys_convertion: :transliteration }
        .must_raise Drawght::Parser::SyntaxError
    end

    it "converts dataset with field transliterated and returns result" do
      local_dataset = dataset.tap do |base|
        base["Sumario"] = base.delete "Sumário/Resumo"
      end
      template = "# {Titulo} - {Sub-titulo}: {Sumario}\n\n{Descricao}"
      result = Drawght.compile template, local_dataset, keys_convertion: :transliteration

      expect(result).must_equal expected
    end

    it "converts dataset with field parameterized and returns result" do
      template = "# {titulo} - {sub-titulo}: {sumario-resumo}\n\n{descricao}"
      result = Drawght.compile template, dataset, keys_convertion: :parameterization

      expect(result).must_equal expected
    end
  end
end
