# frozen_string_literal: true

require "spec_helper"
require "uri/idna/validation/contextj"

RSpec.describe URI::IDNA::Validation::ContextJ do
  latin = "\u0061"
  zwnj = "\u200c"
  zwj = "\u200d"
  virama = "\u094d"
  combining_diaeresis = "\u0308"
  jt_0x4c = "\uA872"
  jt_0x44 = "\u0620"
  jt_0x55 = "\u0621"
  jt_0x52 = "\u0622"
  jt_0x54 = "\u070F"

  describe "RFC 5892 Appendix A.1 (Zero Width Non-Joiner)" do
    it_behaves_like "valid", virama + zwnj
    it_behaves_like "valid", jt_0x4c + zwnj + jt_0x52
    it_behaves_like "valid", jt_0x4c + zwnj + jt_0x44
    it_behaves_like "valid", jt_0x44 + zwnj + jt_0x52
    it_behaves_like "valid", jt_0x44 + zwnj + jt_0x54 + jt_0x52
    it_behaves_like "valid", jt_0x44 + jt_0x54 + zwnj + jt_0x52
    it_behaves_like "valid", jt_0x44 + combining_diaeresis + zwnj + combining_diaeresis + jt_0x52
    it_behaves_like "invalid", zwnj
    it_behaves_like "invalid", latin + zwnj
    it_behaves_like "invalid", jt_0x44 + zwnj + latin
    it_behaves_like "invalid", jt_0x4c + zwnj + latin
    it_behaves_like "invalid", jt_0x44 + zwnj + jt_0x54
    it_behaves_like "invalid", jt_0x54 + zwnj + jt_0x52
    it_behaves_like "invalid", jt_0x55 + zwnj + jt_0x52
    it_behaves_like "invalid", jt_0x4c + zwnj + jt_0x55
    it_behaves_like "invalid", "(#{zwnj}"
    it_behaves_like "invalid", "|#{zwnj}"

    context "with joining types represented by their initials" do
      before do
        stub_const("URI::IDNA::JOINING_TYPES", { "L" => "L".ord, "R" => "R".ord, "U" => "U".ord })
      end

      it_behaves_like "valid", "L#{zwnj}R"

      it "stops at a non-joining character on the left" do
        expect { described_class.call("LU#{zwnj}R") }.to raise_error(URI::IDNA::InvalidCodepointContextError)
      end

      it "stops at a non-joining character on the right" do
        expect { described_class.call("L#{zwnj}UR") }.to raise_error(URI::IDNA::InvalidCodepointContextError)
      end
    end
  end

  describe "RFC 5892 Appendix A.2 (Zero Width Joiner)" do
    it_behaves_like "valid", virama + zwj
    it_behaves_like "invalid", zwj
    it_behaves_like "invalid", "[#{zwj}"
    it_behaves_like "invalid", ".#{zwj}"
    it_behaves_like "invalid", latin + zwj
  end
end
