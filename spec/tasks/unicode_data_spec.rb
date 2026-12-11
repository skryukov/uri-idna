# frozen_string_literal: true

require "stringio"
require "tmpdir"
require_relative "../../tasks/unicode_data"

RSpec.describe UnicodeData do
  let(:cache) { Dir.mktmpdir }

  before do
    shaping = "0628; BEH; D; BEH\n0627; ALEF; R; ALEF\n"
    allow(OpenURI).to receive(:open_uri) do |uri, &block|
      StringIO.open(uri.path.end_with?("/ArabicShaping.txt") ? shaping : "", &block)
    end
  end

  after { FileUtils.remove_entry(cache) }

  it "loads the same joining types with an empty and a warm cache" do
    cold = described_class.new("15.1.0", cache).ucd_as
    allow(OpenURI).to receive(:open_uri).and_raise("Unexpected download from warm cache")
    warm = described_class.new("15.1.0", cache).ucd_as

    expect(warm).to eq(0x0628 => "D", 0x0627 => "R")
    expect(cold).to eq(warm)
  end
end
