# frozen_string_literal: true

# OVERRIDE Spotlight v.4.7.1:
# - Use the correct extension for pngs (including masthead, etc.) in IIIF urls
module Spotlight
  module FeaturedImageDecorator

    def iiif_url
      return if iiif_service_base.blank?
      extension = (self.image.try(:identifier).try(:include?, '.png') ? 'png' : 'jpg' )
      [iiif_service_base, iiif_region || 'full', image_size.join(','), '0', "default.#{extension}"].join('/')
    end

  end
end
Spotlight::FeaturedImage.prepend(Spotlight::FeaturedImageDecorator)