# frozen_string_literal: true
RSpec.describe Spotlight::FeaturedImage do

  describe '#iiif_url' do
    let(:image) { Spotlight::FeaturedImage.new }
    subject { image.iiif_url }

    context 'with an image file' do
      before do
        image.image = file
        image.iiif_tilesource = "foo"
      end

      context 'with a jpg' do
        let(:file) { CarrierWave::SanitizedFile.new("spec/fixtures/Seven_Summits_Map_by_Voros.adrienn_Wikimedia.jpg") }

        it { is_expected.to include("default.jpg") }
      end

      context 'with a png' do
        let(:file) { CarrierWave::SanitizedFile.new("spec/fixtures/Seven+Summits+Elevation+World+Map.png") }

        it { is_expected.to include("default.png") }
      end
    end

    context 'with no image file' do
      it { is_expected.to be_nil }
    end
  end

end