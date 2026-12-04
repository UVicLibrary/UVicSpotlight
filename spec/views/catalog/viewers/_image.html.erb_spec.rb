# frozen_string_literal: true

RSpec.describe "catalog/viewers/_image", type: :view do
  let(:doc) { SolrDocument.new(id: "1-1") }
  let(:exhibit) { Spotlight::Exhibit.new(slug: "test") }

    it 'renders an iframe' do
      render partial: "catalog/viewers/image", locals: { current_exhibit: exhibit, document: doc }

      expect(rendered).to have_css('iframe[src="/spotlight/test/mirador/1-1"]')
      expect(rendered).to match("style=\"width: 100%; min-height: 500px;\"")
    end
end