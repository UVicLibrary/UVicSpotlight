module Spotlight
  module FeaturedImageUploaderDecorator
    extend ActiveSupport::Concern

    # Requirements for making thumbnails from videos
    include VideoThumbnailer

    prepended do
      version :video_thumb, if: :is_video?

      version :video_thumb do
        process generate_thumb:[{:quality => 5, :time_frame => "00:0:10", :file_extension => "jpeg" }]
        def full_filename for_file
          png_name for_file, version_name, "jpeg"
        end
      end
    end

    def cache_dir
      if Rails.env.production?
        "/home/spotlight/tmp_uploads_cache"
      else
        "uploads/tmp"
      end
    end

    def png_name(for_file, version_name, format)
      %Q{#{version_name}_#{for_file.chomp(File.extname(for_file))}.#{format}}
    end

    def is_video?(file)
      file.content_type.include?("video") rescue false
    end

  end
end
Spotlight::FeaturedImageUploader.prepend(Spotlight::FeaturedImageUploaderDecorator)