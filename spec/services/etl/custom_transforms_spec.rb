# frozen_string_literal: true
require 'rails_helper'

RSpec.describe Etl::CustomTransforms do
  let(:pipeline) { double }
  let(:resource) { double(Spotlight::Resources::Upload) }

  before do
    allow(pipeline).to receive(:source).and_return(resource)
  end

  describe 'indexing file type' do
    let(:pipeline) { double }
    let(:resource) { double(Spotlight::Resources::Upload) }

    before do
      allow(pipeline).to receive(:source).and_return(resource)
      allow(resource).to receive(:file_type).and_return("image")
    end

    it 'indexes the file type' do
      expect(Etl::CustomTransforms::AddFileTypeTransform.call({}, pipeline))
        .to eq({ "resource_file_type_ssi" => "image" })
    end
  end

  describe 'date indexing' do
    let(:date_key)  { "spotlight_upload_dc_Date_tesi" }

    describe 'with an invalid date' do
      it 'does not index extra date fields or error out' do
        expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => "N/A" }, nil))
          .to eq({ "spotlight_sort_date_tesi" => nil,
                   "spotlight_upload_dc_Date_tesi" => "N/A",
                   "spotlight_year_range_isim" => [] })
      end
    end

    describe 'with no date' do
      it 'does not index extra date fields or error out' do
        expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ "key" => "hash" }, nil))
          .to eq({ "key" => "hash" })
      end
    end

    describe 'with multiple dates' do
      it 'does not index extra date fields or error out' do
        expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => "1930; 1935-01-09" }, nil))
          .to eq({ "spotlight_sort_date_tesi" => "1930-01-01T00:00:00Z",
                   "spotlight_upload_dc_Date_tesi" => "1930; 1935-01-09",
                   "spotlight_year_range_isim" => [1930,1935] })
      end
    end

    describe 'with EDTF date' do

      context 'with a single date with year-, month-, or day-specificity' do
        context 'and date is after 1000' do
          let(:year) { "1863" }
          let(:month) { "1863-11" }
          let(:day) { "1863-11-21" }

          it 'indexes the correct year range and sort date' do
            expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => year }, nil))
              .to eq({ "spotlight_year_range_isim" => [1863],
                       "spotlight_upload_dc_Date_tesi" => "1863",
                       "spotlight_sort_date_tesi" => "1863-01-01T00:00:00Z" })
            expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => month }, nil))
              .to eq({ "spotlight_year_range_isim" => [1863],
                       "spotlight_upload_dc_Date_tesi" => "1863-11",
                       "spotlight_sort_date_tesi" => "1863-11-01T00:00:00Z" })
            expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => day }, nil))
              .to eq({ "spotlight_year_range_isim" => [1863],
                       "spotlight_upload_dc_Date_tesi" => "1863-11-21",
                       "spotlight_sort_date_tesi" => "1863-11-21T00:00:00Z" })
          end
        end
      end

      context 'and date is before 1000' do
        let(:year) { "900" }
        let(:month) { "900-03" }
        let(:day) { "900-06-01" }

        it 'indexes the correct year range and sort date' do
          expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => year }, nil))
            .to eq({ "spotlight_year_range_isim" => [900],
                     "spotlight_upload_dc_Date_tesi" => "900",
                     "spotlight_sort_date_tesi" => "0900-01-01T00:00:00Z" })
          expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => month }, nil))
            .to eq({ "spotlight_year_range_isim" => [900],
                     "spotlight_upload_dc_Date_tesi" => "900-03",
                     "spotlight_sort_date_tesi" => "0900-03-01T00:00:00Z" })
          expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => day }, nil))
            .to eq({ "spotlight_year_range_isim" => [900],
                     "spotlight_upload_dc_Date_tesi" => "900-06-01",
                     "spotlight_sort_date_tesi" => "0900-06-01T00:00:00Z" })
        end
      end

      context 'with uncertain (?), approximate (~), or uncertain & approximate (%) dates' do
        let(:approx) { "1965-10~/1975-11~" }
        let(:uncertain) { "1965-10?/1970-10?" }
        let(:approx_and_uncertain) { "1965-10%/1975-11%" }

        it 'indexes the correct year range and sort date' do
          expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => approx }, nil))
            .to eq({ "spotlight_year_range_isim" => [*1965..1975],
                     "spotlight_upload_dc_Date_tesi" => "1965-10~/1975-11~",
                     "spotlight_sort_date_tesi" => "1965-10-01T00:00:00Z" })
          expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => uncertain }, nil))
            .to eq({ "spotlight_year_range_isim" => [*1965..1970],
                     "spotlight_upload_dc_Date_tesi" => "1965-10?/1970-10?",
                     "spotlight_sort_date_tesi" => "1965-10-01T00:00:00Z" })
          expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => approx_and_uncertain }, nil))
            .to eq({ "spotlight_year_range_isim" => [*1965..1975],
                     "spotlight_upload_dc_Date_tesi" => "1965-10%/1975-11%",
                     "spotlight_sort_date_tesi" => "1965-10-01T00:00:00Z" })
        end
      end

      context 'when date is a season' do
        let(:season) { "2011-22" }

        it 'indexes the correct year range and sort date' do
          expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => season }, nil))
            .to eq({ "spotlight_year_range_isim" => [2011],
                     "spotlight_upload_dc_Date_tesi" => "2011-22",
                     "spotlight_sort_date_tesi" => "2011-06-01T00:00:00Z" })
        end
      end

      context 'when date is a century' do
        context 'before 1000' do
          let(:century) { "9XX" }

          it 'indexes the correct year range and sort date' do
            expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => century }, nil))
              .to eq({ "spotlight_year_range_isim" => [*900..999],
                       "spotlight_upload_dc_Date_tesi" => "9XX",
                       "spotlight_sort_date_tesi" => "0900-01-01T00:00:00Z" })
          end
        end

        context 'after 1000' do
          let(:century) { "19XX" }

          it 'indexes the correct year range and sort date' do
            expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => century }, nil))
              .to eq({ "spotlight_year_range_isim" => [*1900..1999],
                       "spotlight_upload_dc_Date_tesi" => "19XX",
                       "spotlight_sort_date_tesi" => "1900-01-01T00:00:00Z" })
          end
        end
      end

      context 'when date is a decade' do
        context 'before 1000' do
          let(:decade) { "97X" }

          it 'indexes the correct year range and sort date' do
            expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => decade }, nil))
              .to eq({ "spotlight_year_range_isim" => [*970..979],
                       "spotlight_upload_dc_Date_tesi" => "97X",
                       "spotlight_sort_date_tesi" => "0970-01-01T00:00:00Z" })
          end
        end

        context 'after 1000' do
          let(:decade) { "192X" }

          it 'indexes the correct year range and sort date' do
            expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => decade }, nil))
              .to eq({ "spotlight_year_range_isim" => [*1920..1929],
                       "spotlight_upload_dc_Date_tesi" => "192X",
                       "spotlight_sort_date_tesi" => "1920-01-01T00:00:00Z" })
          end
        end
      end

      context 'when date is an interval' do
        let(:date) { "1989-11-09/1990-01-07" }

        it 'indexes the correct year range and sort date' do
          expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => date }, nil))
            .to eq({ "spotlight_year_range_isim" => [1989, 1990],
                     "spotlight_upload_dc_Date_tesi" => "1989-11-09/1990-01-07",
                     "spotlight_sort_date_tesi" => "1989-11-09T00:00:00Z" })
        end

        context 'that is open-ended' do
          let(:open_start) { "../1900" }
          let(:open_end) { "1900/.." }
          let(:pre_1000_start) { "950/.." }
          let(:pre_1000_end) { "../800" }

          it 'indexes the correct year range and sort date' do
            expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => open_start }, nil))
              .to eq({ "spotlight_year_range_isim" => [1900],
                       "spotlight_upload_dc_Date_tesi" => "../1900",
                       "spotlight_sort_date_tesi" => "1900-01-01T00:00:00Z" })
            expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => open_end }, nil))
              .to eq({ "spotlight_year_range_isim" => [1900],
                       "spotlight_upload_dc_Date_tesi" => "1900/..",
                       "spotlight_sort_date_tesi" => "1900-01-01T00:00:00Z" })
            expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => pre_1000_start }, nil))
              .to eq({ "spotlight_year_range_isim" => [950],
                       "spotlight_upload_dc_Date_tesi" => "950/..",
                       "spotlight_sort_date_tesi" => "0950-01-01T00:00:00Z" })
            expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => pre_1000_end }, nil))
              .to eq({ "spotlight_year_range_isim" => [800],
                       "spotlight_upload_dc_Date_tesi" => "../800",
                       "spotlight_sort_date_tesi" => "0800-01-01T00:00:00Z" })
          end
        end

        context 'including date(s) before 1000' do
          let(:interval) { "950/1000" }
          let(:interval_before_1000) { "950/970" }

          it 'indexes the correct year range and sort date' do
            expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => interval }, nil))
              .to eq({ "spotlight_year_range_isim" => [*950..1000],
                       "spotlight_upload_dc_Date_tesi" => "950/1000",
                       "spotlight_sort_date_tesi" => "0950-01-01T00:00:00Z" })
            expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => interval_before_1000 }, nil))
              .to eq({ "spotlight_year_range_isim" => [*950..970],
                       "spotlight_upload_dc_Date_tesi" => "950/970",
                       "spotlight_sort_date_tesi" => "0950-01-01T00:00:00Z" })
          end
        end
      end

      context 'when date is a set' do
        # See https://www.loc.gov/standards/datetime/
        context 'with dates described in the original LOC spec' do
          let(:single_choice) { "[1667,1668,1670..1672]" } # One of the years 1667, 1668, 1670, 1671, 1672
          let(:inclusive) { "{1667,1668,1670..1672}" } # All of the years 1667, 1668, 1670, 1671, 1672

          it 'indexes the correct fields' do
            expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => single_choice }, nil))
              .to eq({ "spotlight_year_range_isim" => [1667, 1668, 1670, 1671, 1672],
                       "spotlight_upload_dc_Date_tesi" => "[1667,1668,1670..1672]",
                       "spotlight_sort_date_tesi" => "1667-01-01T00:00:00Z" })
            expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => inclusive }, nil))
              .to eq({ "spotlight_year_range_isim" => [1667, 1668, 1670, 1671, 1672],
                       "spotlight_upload_dc_Date_tesi" => "{1667,1668,1670..1672}",
                       "spotlight_sort_date_tesi" => "1667-01-01T00:00:00Z" })
          end
        end
      end

        context 'with dates not described in the LOC spec, such as intervals, seasons, etc.' do

          context 'with a single-choice list enclosed with []' do
            let(:interval_set) { "[1965/1969,1975/1979]" }
            let(:season_set) { "[1969-22,1979-24]" }
            let(:decade_set) { "[196X,198X]" }
            let(:century_set) { "[19XX,2026]" }

            it 'indexes the correct year range and sort date' do
              expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => interval_set }, nil))
                .to eq({ "spotlight_sort_date_tesi" => "1965-01-01T00:00:00Z",
                         "spotlight_upload_dc_Date_tesi" => "[1965/1969,1975/1979]",
                         "spotlight_year_range_isim" => [1965, 1966, 1967, 1968, 1969, 1975, 1976, 1977, 1978, 1979] })

              expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => season_set }, nil))
                .to eq({ "spotlight_sort_date_tesi" => "1969-06-01T00:00:00Z",
                         "spotlight_upload_dc_Date_tesi" => "[1969-22,1979-24]",
                         "spotlight_year_range_isim" => [1969, 1979, 1980] })

              expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => decade_set }, nil))
                .to eq({ "spotlight_sort_date_tesi" => "1960-01-01T00:00:00Z",
                         "spotlight_upload_dc_Date_tesi" => "[196X,198X]",
                         "spotlight_year_range_isim" => ([*1960..1969] + [*1980..1989]).flatten })

              expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => century_set }, nil))
                .to eq({ "spotlight_sort_date_tesi" => "1900-01-01T00:00:00Z",
                         "spotlight_upload_dc_Date_tesi" => "[19XX,2026]",
                         "spotlight_year_range_isim" => ([*1900..1999] + [2026]).flatten })
            end
          end

          context 'with an inclusive list enclosed with {}' do
            let(:interval_set) { "{1965/1969,1975/1979}" }
            let(:season_set) { "{1969-22,1979-24}" }
            let(:decade_set) { "{196X,198X}" }
            let(:century_set) { "{19XX,2026}" }

            it 'indexes the correct year range and sort date' do
              expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => interval_set }, nil))
                .to eq({ "spotlight_sort_date_tesi" => "1965-01-01T00:00:00Z",
                         "spotlight_upload_dc_Date_tesi" => "{1965/1969,1975/1979}",
                         "spotlight_year_range_isim" => [1965, 1966, 1967, 1968, 1969, 1975, 1976, 1977, 1978, 1979] })

              expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => season_set }, nil))
                .to eq({ "spotlight_sort_date_tesi" => "1969-06-01T00:00:00Z",
                         "spotlight_upload_dc_Date_tesi" => "{1969-22,1979-24}",
                         "spotlight_year_range_isim" => [1969, 1979, 1980] })

              expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => decade_set }, nil))
                .to eq({ "spotlight_sort_date_tesi" => "1960-01-01T00:00:00Z",
                         "spotlight_upload_dc_Date_tesi" => "{196X,198X}",
                         "spotlight_year_range_isim" => ([*1960..1969] + [*1980..1989]).flatten })

              expect(Etl::CustomTransforms::AddDateFieldsTransform.call({ date_key => century_set }, nil))
                .to eq({ "spotlight_sort_date_tesi" => "1900-01-01T00:00:00Z",
                         "spotlight_upload_dc_Date_tesi" => "{19XX,2026}",
                         "spotlight_year_range_isim" => ([*1900..1999] + [2026]).flatten })
            end
          end
        end

      end
  end

  describe 'facet indexing' do
    let(:data) do
      {
        "spotlight_upload_dc_Subjects_tesim" => "Subject",
        "spotlight_upload_dc_Subjects_ftesim" => "Subject facet",
        "spotlight_upload_dc_Date-Created_Searchable_tesi" => "Date searchable",
        "spotlight_upload_dc_Date-Created_Searchable_ftesi" => "Date searchable facet",
        "spotlight_upload_dc_Type_Genre_ftesim" => "Genre facet",
        "spotlight_upload_Format_tesim" => "Format",
        "spotlight_upload_Language_ftesim" => "Language facet",
        "spotlight_upload_dc_Relation_IsPartOf_Collection_ftesim" => "Collection facet",
        "spotlight_upload_dc_Coverage-Spatial_Location_tesim" => "Location",
        "spotlight_upload_dc_Coverage-Spatial_Location_ftesim" => "Location facet",
        "spotlight_upload_Coverage-Temporal_tesim" => "Coverage Temporal",
        "spotlight_upload_dc_Subject_People_ftesim" => "People facet"
      }
    end

    it 'indexes the facet data to the correct ssim fields' do
      expect(Etl::CustomTransforms::TransformFacetFieldsTransform.call(data, nil)).to eq(data.merge(
        { "spotlight_upload_dc_Subjects_facet_ssim" => ["Subject facet"],
          "spotlight_upload_dc_Date-Created_Searchable_facet_ssim" => ["Date searchable facet"],
          "spotlight_upload_dc_Type_Genre_facet_ssim" => ["Genre facet"],
          "spotlight_upload_Format_facet_ssim" => ["Format"],
          "spotlight_upload_Language_facet_ssim" => ["Language facet"],
          "spotlight_upload_dc_Relation_IsPartOf_Collection_facet_ssim" => ["Collection facet"],
          "spotlight_upload_dc_Coverage-Spatial_Location_facet_ssim" => ["Location facet"],
          "spotlight_upload_Coverage-Temporal_facet_ssim" => ["Coverage Temporal"],
          "spotlight_upload_dc_Subject_People_facet_ssim" => ["People facet"] }
      ))
    end
  end

  describe 'indexing sort fields' do
    describe 'title sort' do

      context 'item with a title' do
        it 'indexes the title' do
          expect(Etl::CustomTransforms::AddSortFieldsTransform.call({ "full_title_tesim" => "Title" }, pipeline))
            .to eq({ "full_title_tesim" => "Title", "sort_title_ssi" => "Title" })
        end
      end

      context 'item with no title' do
        before { allow(resource).to receive(:compound_id).and_return("1-1") }

        it 'indexes the document id' do
          expect(Etl::CustomTransforms::AddSortFieldsTransform.call({}, pipeline))
            .to eq({ "sort_title_ssi" => "1-1" })
        end
      end
    end
  end

  describe 'indexing compound object fields' do
    context 'with a compound object' do
      let(:resource) { Spotlight::Resources::Upload.new(compound_ids: ["1-1", "1-2"]) }

      before do
        allow(SolrDocument).to receive(:find).and_return(SolrDocument.new(resource_file_type_ssi: "image"))
      end

      it "indexes compound_ids and first child's file type" do
        expect(Etl::CustomTransforms::AddCompoundObjectFieldsTransform.call({}, pipeline))
          .to eq({ "compound_ids_ssim" => ["1-1", "1-2"], "child_file_type_ssi" => "image" })
      end
    end

    context 'without a compound object' do
      before do
        allow(resource).to receive(:compound_ids).and_return([])
      end

      it "does not index compound object fields" do
        expect(Etl::CustomTransforms::AddCompoundObjectFieldsTransform.call({ "random_data_ssi" => "random" }, pipeline))
          .to eq({ "random_data_ssi" => "random" })
      end
    end
  end

  describe 'child object fields' do
    context 'WITHOUT a child object' do
      it 'returns the data hash' do
        expect(Etl::CustomTransforms::AddChildObjectFieldsTransform.call({ id: "1-3" }, pipeline))
          .to eq({ id: "1-3" })
      end
    end

    context 'with a child object' do
      before do
        allow_any_instance_of(ActiveRecord::Relation).to receive(:find)
          .and_return(Spotlight::Resources::Upload.new(id: 1, exhibit_id: 1, compound_ids: ["1-3"]))
      end

      it 'indexes the parent id' do
        expect(Etl::CustomTransforms::AddChildObjectFieldsTransform.call({ id: "1-3" }, pipeline))
          .to eq({ id: "1-3", "parent_ids_ssim" => ["1-1"] })
      end
    end
  end

  describe 'indexing file URL' do
    context 'with a compound object or image' do
      before { allow(resource).to receive(:file_type).and_return("image") }

      it 'returns the data hash' do
        expect(Etl::CustomTransforms::AddUploadFileUrlTransform.call({ "random_data_ssi" => "random" }, pipeline))
          .to eq({ "random_data_ssi" => "random" })
      end
    end

    context 'with a different file type' do
      let(:upload) { double(Spotlight::FeaturedImage) }

      before do
        allow(resource).to receive(:file_type).and_return("video")
        allow(resource).to receive(:upload).and_return(upload)
        allow(upload).to receive(:image_url).and_return("path/to/file")
      end

      it 'returns the data hash' do
        expect(Etl::CustomTransforms::AddUploadFileUrlTransform.call({ "random_data_ssi" => "random" }, pipeline))
          .to eq({ "random_data_ssi" => "random",
                   "upload_file_url_ssi" => "path/to/file" })
      end
    end
  end

  describe 'indexing 3D model' do
    context 'with a 3D model URL' do
      it 'indexes Kompakkt model ID' do
        expect(Etl::CustomTransforms::AddModelIdTransform.call(
          { "spotlight_upload_3d_model_url_tesim" => "https://kompakkt.de/entity/foo" }, pipeline)
        ).to eq({ "spotlight_upload_3d_model_url_tesim" => "https://kompakkt.de/entity/foo",
                  "spotlight_upload_3d_model_id_tesim" => "foo" })
      end
    end

    context 'without a 3D model URL' do
      it 'returns the data hash' do
        expect(Etl::CustomTransforms::AddModelIdTransform.call({ "random_data_ssi" => "random" }, pipeline))
          .to eq({ "random_data_ssi" => "random" })
      end
    end
  end

end