# frozen_string_literal: true

require "spec_helper"

RSpec.describe URI::IDNA do
  describe ".lookup" do
    subject(:lookup) { described_class.lookup(input, **options) }

    let(:options) { {} }
    let(:input) { "ハロー・ワールド.jp" }
    let(:result) { "xn--gdkl8fhk5egc.jp" }

    it { is_expected.to eq(result) }

    context "when the input is already ASCII" do
      let(:input) { result }

      it { is_expected.to eq(result) }
    end

    context "when the input is not a valid domain" do
      let(:input) { "34--hyphens.com" }

      it "raises an error" do
        expect { lookup }.to raise_error(URI::IDNA::Error)
      end
    end

    context "with the two ZWNJs from Libidn2's lookup test" do
      # https://gitlab.com/libidn/libidn2/-/blob/v2.3.8/tests/test-lookup.c#L729-733
      let(:input) { "\u0628\u200C\u0627\u200C\u0627" }

      it "rejects the second ZWNJ after a right-joining alef" do
        expect { lookup }.to raise_error(URI::IDNA::InvalidCodepointContextError, /U\+200C at position 4\b/)
      end
    end

    context "with options" do
      let(:input) { "34--hyphens.com" }
      let(:options) { { check_hyphens: false } }

      it { is_expected.to eq(input) }
    end
  end

  describe ".register" do
    subject(:register) { described_class.register(alabel: alabel, ulabel: ulabel, **options) }

    let(:options) { {} }
    let(:result) { "xn--gdkl8fhk5egc.jp" }
    let(:alabel) { result }
    let(:ulabel) { "ハロー・ワールド.jp" }

    it { is_expected.to eq(result) }

    context "when only alabel is provided" do
      let(:ulabel) { nil }

      it { is_expected.to eq(result) }
    end

    context "when only ulabel is provided" do
      let(:alabel) { nil }

      it { is_expected.to eq(result) }
    end

    context "when the input is not a valid domain" do
      let(:alabel) { "34--hyphens.com" }
      let(:ulabel) { "34--hyphens.com" }

      it "raises an error" do
        expect { register }.to raise_error(URI::IDNA::Error)
      end
    end

    context "with options" do
      let(:alabel) { "34--hyphens.com" }
      let(:ulabel) { "34--hyphens.com" }
      let(:options) { { check_hyphens: false } }

      it { is_expected.to eq(alabel) }
    end
  end

  describe ".to_unicode" do
    subject(:to_unicode) { described_class.to_unicode(input, **options) }

    let(:options) { {} }
    let(:input) { "xn--gdkl8fhk5egc.jp" }
    let(:result) { "ハロー・ワールド.jp" }

    it { is_expected.to eq(result) }

    context "when the input is already Unicode" do
      let(:input) { result }

      it { is_expected.to eq(result) }
    end

    context "when the input is not a valid domain" do
      let(:input) { "34--hyphens.com" }

      it "raises an error" do
        expect { to_unicode }.to raise_error(URI::IDNA::Error)
      end
    end

    context "with options" do
      let(:input) { "34--hyphens.com" }
      let(:options) { { check_hyphens: false } }

      it { is_expected.to eq(input) }
    end

    context "when the A-label has characters that are not Punycode digits" do
      let(:input) { "xn--a-:.com" }
      let(:options) { { use_std3_ascii_rules: false } }

      it "raises an error" do
        expect { to_unicode }.to raise_error(URI::IDNA::Error)
      end
    end

    context "when the A-label decodes to a code point above U+10FFFF" do
      let(:input) { "xn--gu34hj6d.com" }

      it "raises an error" do
        expect { to_unicode }.to raise_error(URI::IDNA::Error)
      end
    end
  end

  describe ".to_ascii" do
    subject(:to_ascii) { described_class.to_ascii(input, **options) }

    let(:options) { {} }
    let(:input) { "ハロー・ワールド.jp" }
    let(:result) { "xn--gdkl8fhk5egc.jp" }

    it { is_expected.to eq(result) }

    context "when the input is already ASCII" do
      let(:input) { result }

      it { is_expected.to eq(result) }
    end

    context "when the input is not a valid domain" do
      let(:input) { "34--hyphens.com" }

      it "raises an error" do
        expect { to_ascii }.to raise_error(URI::IDNA::Error)
      end
    end

    context "when STD3 rules are disabled" do
      # https://github.com/unicode-org/icu/blob/release-78.3/icu4c/source/test/intltest/uts46test.cpp#L245-L249
      let(:input) { "a z.xn--4db.edu" }
      let(:options) { { use_std3_ascii_rules: false } }

      it "rejects a space in a left-to-right label of a Bidi domain" do
        expect { to_ascii }.to raise_error(URI::IDNA::BidiError)
      end
    end

    context "with options" do
      let(:input) { "34--hyphens.com" }
      let(:options) { { check_hyphens: false } }

      it { is_expected.to eq(input) }
    end
  end

  describe ".whatwg_to_unicode" do
    subject(:whatwg_to_unicode) { described_class.whatwg_to_unicode(input, **options) }

    let(:options) { {} }
    let(:input) { "xn--gdkl8fhk5egc.jp" }
    let(:result) { "ハロー・ワールド.jp" }

    it { is_expected.to eq(result) }

    context "when the input is already Unicode" do
      let(:input) { result }

      it { is_expected.to eq(result) }
    end

    context "when the input is not a valid domain" do
      let(:input) { "under_scored.com" }

      it "raises an error" do
        expect { whatwg_to_unicode }.to raise_error(URI::IDNA::Error)
      end
    end

    context "with options" do
      let(:input) { "under_scored.com" }
      let(:options) { { be_strict: false } }

      it { is_expected.to eq(input) }
    end
  end

  describe ".whatwg_to_ascii" do
    subject(:whatwg_to_ascii) { described_class.whatwg_to_ascii(input, **options) }

    let(:options) { {} }
    let(:input) { "ハロー・ワールド.jp" }
    let(:result) { "xn--gdkl8fhk5egc.jp" }

    it { is_expected.to eq(result) }

    context "when the input is already ASCII" do
      let(:input) { result }

      it { is_expected.to eq(result) }
    end

    context "when the input is not a valid domain" do
      let(:input) { "under_scored.com" }

      it "raises an error" do
        expect { whatwg_to_ascii }.to raise_error(URI::IDNA::Error)
      end
    end

    context "with options" do
      let(:input) { "under_scored.com" }
      let(:options) { { be_strict: false } }

      it { is_expected.to eq(input) }
    end

    context "when the result is empty" do
      ["", "\u00AD"].each do |domain|
        it "raises an error for #{domain.dump}" do
          expect { described_class.whatwg_to_ascii(domain, be_strict: false) }
            .to raise_error(URI::IDNA::Error, "Empty domain")
        end
      end

      it "doesn't raise an error for empty labels" do
        expect(described_class.whatwg_to_ascii("..", be_strict: false)).to eq("..")
      end
    end

    context "when the result contains a forbidden domain code point" do
      # https://url.spec.whatwg.org/#forbidden-domain-code-point
      [*"\u0000".."\u0020", *"#%/:<>?@[\\]^|".chars, "\u007F"].each do |char|
        it "raises an error for #{char.dump}" do
          expect { described_class.whatwg_to_ascii("a#{char}b", be_strict: false) }
            .to raise_error(URI::IDNA::InvalidCodepointError)
        end
      end

      # These are mapped to "%", "a b" and "a/c"
      ["\uFF05", "a\u00A0b", "\u2100"].each do |domain|
        it "raises an error for #{domain.dump}" do
          expect { described_class.whatwg_to_ascii(domain, be_strict: false) }
            .to raise_error(URI::IDNA::InvalidCodepointError)
        end
      end

      it "doesn't raise an error for other ASCII code points" do
        domain = "!\"$&'()*+,-;=_`{}~"
        expect(described_class.whatwg_to_ascii(domain, be_strict: false)).to eq(domain)
      end
    end
  end
end
