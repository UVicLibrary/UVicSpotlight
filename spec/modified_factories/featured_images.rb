# frozen_string_literal: true
FactoryBot.modify do
  factory :featured_image, class: 'Spotlight::FeaturedImage' do
    trait :image do
      image {
        Rack::Test::UploadedFile.new(File.expand_path(Spotlight::Engine.root.join('spec', 'fixtures', 'avatar.png'), __dir__), "image/jpeg")
      }
      iiif_tilesource { 'http://127.0.0.1:9999/images/78' }
    end

    trait :video do
      image {
        Rack::Test::UploadedFile.new(File.expand_path(Spotlight::Engine.root.join('spec', 'fixtures', 'avatar.png'), __dir__), "video/mp4")
      }
    end

    trait :audio do
      image {
        Rack::Test::UploadedFile.new(File.expand_path(Spotlight::Engine.root.join('spec', 'fixtures', 'avatar.png'), __dir__), "audio/mpeg")
      }
    end

    trait :pdf do
      image {
        Rack::Test::UploadedFile.new(File.expand_path(Spotlight::Engine.root.join('spec', 'fixtures', 'avatar.png'), __dir__), "application/pdf")
      }
    end

    trait :model do
      image {
        Rack::Test::UploadedFile.new(File.expand_path(Spotlight::Engine.root.join('spec', 'fixtures', 'avatar.png'), __dir__), "model/obj")
      }
    end
  end
end