# encoding: utf-8

describe "drawght" do
  describe "when load template" do
    it "returns compiler" do
      template = "{name} v{version} ({release date}/{start-at})"
      compiler = Drawght.load_template template

      expect(compiler).must_be_instance_of Drawght::Compiler
    end
  end

  describe "when compile" do
    it "returns template converted" do
      template = "{name} v{version} ({release date}/{start-at})"
      result = Drawght.compile template, {
        name: "Drawght",
        version: "0.1.0",
        "release date" =>  "2021-07-01",
        "start-at" => "2021-06-30",
      }

      expect(result).must_equal "Drawght v0.1.0 (2021-07-01/2021-06-30)"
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
      local_dataset = dataset.dup.tap do |base|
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
