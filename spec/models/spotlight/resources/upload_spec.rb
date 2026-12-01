# frozen_string_literal: true
RSpec.describe Spotlight::Resources::Upload do

  describe '#to_solr' do
    let(:resource) { FactoryBot.create(:uploaded_resource) }

    context 'with an image upload' do
      before { allow(resource).to receive(:file_type).and_return("image") }

      it 'returns image fields for indexing' do
        expect(resource.to_solr.keys).to include(:spotlight_full_image_width_ssm,
                                                 :spotlight_full_image_height_ssm,
                                                 :thumbnail_url_ssm, :iiif_manifest_url_ssi)
      end
    end

    context 'with a different file type' do
      before { allow(resource).to receive(:file_type).and_return("audio") }

      it 'returns the thumbnail field for indexing' do
        expect(resource.to_solr).to eq({ thumbnail_url_ssm: "/core/audio.png" })
      end
    end
  end

  describe '#save' do
    let(:resource) { FactoryBot.build(:uploaded_resource) }

    it 'saves the filename' do
      resource.save
      expect(resource.file_name).to eq "avatar.png"
    end
  end
end