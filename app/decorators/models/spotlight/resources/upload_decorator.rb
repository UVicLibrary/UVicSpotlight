# frozen_string_literal: true

# OVERRIDE Spotlight v.4.7.1:
# - Set file name when saving a Spotlight::Resources::Upload
# - Index thumbnails for non-image file types
module Spotlight
  module Resources
    module UploadDecorator

      # Modified to fit file types other than images.
      def to_solr
        if self.file_type == "image"
          image_index_fields
        else
          { Spotlight::Engine.config.thumbnail_field => ThumbnailService.new(self).create_thumbnail }
        end
      end

      def save
        self.file_name = self.upload.image.file.filename if self.compound_ids.blank?
        super
      end

      private

      def image_index_fields
        dimensions = Riiif::Image.new(upload_id).info
        {
          spotlight_full_image_width_ssm: dimensions.width,
          spotlight_full_image_height_ssm: dimensions.height,
          Spotlight::Engine.config.thumbnail_field => Spotlight::Engine.config.iiif_service.thumbnail_url(upload),
          Spotlight::Engine.config.iiif_manifest_field => Spotlight::Engine.config.iiif_service.manifest_url(exhibit, self)
        }
      end

    end
  end
end
Spotlight::Resources::Upload.prepend(Spotlight::Resources::UploadDecorator)