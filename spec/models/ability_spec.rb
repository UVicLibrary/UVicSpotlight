# frozen_string_literal: true
require 'cancan/matchers'

RSpec.describe Ability do
  subject { Ability.new(user) }

  context 'with a superadmin' do
    let(:user) { FactoryBot.create(:site_admin) }

    it  { is_expected.to be_able_to(:bulk_update, Spotlight::Exhibit) }
    it  { is_expected.to be_able_to(:manage, User) }
  end

  context 'with an exhibit owner' do
    let(:user) { FactoryBot.create(:exhibit_admin) }
    let(:exhibit) { user.roles.find_by(resource_type: "Spotlight::Exhibit").resource }

    it  { is_expected.not_to be_able_to(:bulk_update, Spotlight::Exhibit) }
    it  { is_expected.not_to be_able_to(:manage, User) }
  end

  context 'with an exhibit viewer' do
    let(:user) { FactoryBot.create(:user, :with_exhibit_role, role: 'viewer') }
    let(:exhibit) { user.roles.find_by(resource_type: "Spotlight::Exhibit").resource }
    let(:page) { Spotlight::Page.create(exhibit_id: exhibit.id, published: false) }

    it { is_expected.to be_able_to(:read, page) }
  end

end