# frozen_string_literal: true
RSpec.describe Spotlight::FeaturedImageUploader do

  describe '#cache_dir' do
    let(:uploader) { Spotlight::FeaturedImage.new.image }
    subject { uploader.cache_dir }

    context 'in production' do
      before { allow(Rails.env).to receive(:production?).and_return true }

      it { is_expected.to eq "/home/spotlight/tmp_uploads_cache" }
    end

    context 'in a dev or test environment' do
      it { is_expected.to eq "uploads/tmp" }
    end
  end

  describe '#is_video?' do

    context 'with a video' do
      let(:uploader) { FactoryBot.create(:featured_image, :video).image }
      subject { uploader.is_video?(uploader.file) }

      it 'is true' do
        expect(subject).to be true
      end
    end

    context 'with another file type' do
      let(:uploader) { FactoryBot.create(:featured_image, :image).image }
      subject { uploader.is_video?(uploader.file) }

      it { is_expected.to be false }
    end

    context 'with an invalid featured image upload' do
      let(:uploader) { Spotlight::FeaturedImage.new.image }
      subject { uploader.is_video?(uploader.file) }

      it { is_expected.to be false }
    end
  end

end