module Spotlight
  module ResourceDecorator
    extend ActiveSupport::Concern

    prepended do
      before_destroy :destroy_sidecar, :delete_document
      serialize :compound_ids, type: Array
    end

    # Needed for indexing thumbnails for 3D models uploaded to Kompakkt
    MODEL_BASE_URL = "https://kompakkt.de"

    def file_type
      if self.compound_ids?
        "compound object"
      else
        # Use CarrierWave's detected mime type. Try to derive it from the file name
        # if mime type isn't available
        mime_type = self.try(:upload).try(:image).try(:content_type) || mime_type_from_file_name
        return "unknown" unless mime_type
        case
        when mime_type.include?("image")
          "image"
        when mime_type.include?("video")
          "video"
        when mime_type.include?("audio")
          "audio"
        when mime_type.include?("pdf")
          "pdf"
        when ['stl', 'obj', '3ds', 'zip'].any? { |ext| mime_type.include?(ext) }
          "model"
        else
          "unknown"
        end
      end
    end

    def compound_object?
      self.file_type == "compound object"
    end

    def first_child
      return nil unless self.compound_object?
      Spotlight::Resource.find(self.compound_ids.first.split("-").last.to_i)
    end

    private

    def mime_type_from_file_name
      Rack::Mime.mime_type(File.extname(self.file_name)) if self.file_name
    end

    def destroy_sidecar
      self.solr_document_sidecars.each(&:destroy!)
    end

    def delete_document
      solr = RSolr.connect url: Blacklight::Configuration.new.connection_config[:url]
      doc_id = self.compound_id
      solr.delete_by_id doc_id
      solr.commit
    end
  end
end
Spotlight::Resource.prepend(Spotlight::ResourceDecorator)