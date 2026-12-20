# encoding: utf-8

describe "drawght transliterator" do
  class Transliterator
    include Drawght::Transliterator
  end

  def transliterator
    @transliterator ||= Transliterator.new
  end

  def transliterations
    return {
      "Sumário" => "Sumario",
      "Documentação" => "Documentacao",
      "Atribução atribuída no período tranqüilo" => "Atribucao atribuida no periodo tranquilo",
      "ÁÍÚÉÓ ÃÕ ÂÊÔ ÀÌÙÈÒ ÄÏÜËÖ Ç" => "AIUEO AO AEO AIUEO AIUEO C",
      "áíúéó ãõ âêô àìùèò äïüëö ç" => "aiueo ao aeo aiueo aiueo c",
    }
  end

  describe "when transliterates" do
    it "converts transliterating characters to ASCII" do
      for (input, expected) in transliterations
        expect(transliterator.transliterate input).must_equal expected
      end
    end
  end

  def parameterizations
    return {
      "Sumário" => "sumario",
      "Documentação" => "documentacao",
      "Atribução atribuída no período tranqüilo" => "atribucao-atribuida-no-periodo-tranquilo",
      "ÁÍÚÉÓ ÃÕ ÂÊÔ ÀÌÙÈÒ ÄÏÜËÖ Ç" => "aiueo-ao-aeo-aiueo-aiueo-c",
      "áíúéó ãõ âêô àìùèò äïüëö ç" => "aiueo-ao-aeo-aiueo-aiueo-c",
      "usuario@algum.com.br" => "usuario-algum.com.br", # Could this really be it?
    }
  end

  describe "when parameterizes" do
    it "converts parameterizing characters" do
      for (input, expected) in parameterizations
        expect(transliterator.parameterize input).must_equal expected
      end
    end
  end
end
