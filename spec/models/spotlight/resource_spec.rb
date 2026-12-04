# frozen_string_literal: true
RSpec.describe Spotlight::Resource do
  let(:resource) { Spotlight::Resource.new(type: "Spotlight::Resources::Upload") }
  let(:compound_object) { Spotlight::Resource.new(compound_ids: ["1-2","1-3"]) }

  describe '#file_type' do
    subject { resource.file_type }
    before { resource.upload = image }

    context 'without a file or file name' do
      let(:image) { Spotlight::FeaturedImage.new }
      it { is_expected.to eq "unknown" }
    end

    context 'without a file but with a file name' do
      let(:image) { Spotlight::FeaturedImage.new }
      before { resource.file_name = "test.jpg" }

      it { is_expected.to eq "image" }
    end

    context 'with an image' do
      let(:image) { FactoryBot.create(:featured_image, :image) }
      it { is_expected.to eq "image" }
    end

    context 'with a video' do
      let(:image) { FactoryBot.create(:featured_image, :video) }
      it { is_expected.to eq "video" }
    end

    context 'with audio' do
      let(:image) { FactoryBot.create(:featured_image, :audio) }
      it { is_expected.to eq "audio" }
    end

    context 'with a pdf' do
      let(:image) { FactoryBot.create(:featured_image, :pdf) }
      it { is_expected.to eq "pdf" }
    end
  end

  describe '#compound_object?' do
    context 'with a compound object' do
      subject { compound_object.compound_object? }

      it { is_expected.to be true }
    end

    context 'WITHOUT a compound object' do
      subject { resource.compound_object? }

      it { is_expected.to be false }
    end
  end

  describe '#destroy' do
    let(:resource) { FactoryBot.create(:uploaded_resource) }

    before do
      resource.solr_document_sidecars = [resource.sidecar]
      resource.save
      resource.reindex
    end

    it "deletes associated document and sidecars without deleting the featured image" do
      expect(SolrDocument.find(resource.compound_id)).to be_a(SolrDocument)
      expect { resource.destroy }.to change { Spotlight::SolrDocumentSidecar.count }.by(-1)
                                  .and change { Spotlight::Resource.count }.by(-1)
                                  .and not_change { Spotlight::FeaturedImage.count }
      expect { SolrDocument.find(resource.compound_id) }.to raise_error(Blacklight::Exceptions::RecordNotFound)
    end
  end

  describe '#first-child' do
    context 'with a compound object' do
      let(:child) { Spotlight::Resource.new(type: "Spotlight::Resources::Upload") }

      before do
        allow(Spotlight::Resource).to receive(:find).with(2).and_return(child)
      end

      it "returns the first resource in the parent's compound ids" do
        expect(compound_object.first_child).to eq child
      end
    end

    context 'WITHOUT a compound object' do
      it 'returns nil' do
        expect(resource.first_child).to be_nil
      end
    end
  end

end