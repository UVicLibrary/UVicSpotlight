# frozen_string_literal: true
RSpec.describe 'user management', type: :request do

  let(:superadmin) { FactoryBot.create(:site_admin) }
  let(:user) { FactoryBot.create(:exhibit_admin) }

  context 'when not authorized' do
    before { sign_in user }

    it 'does not display the Manage Users page' do
      get "/spotlight/admin_users"
      expect(response.status).not_to eq(200)
      expect(flash[:alert]).to eq "You are not authorized to access this page."
    end
  end

  context 'when authorized' do
    before do
      sign_in superadmin
    end

    it 'renders the correct content and buttons' do
      user # Create the non-admin user
      get "/spotlight/admin_users"
      expect(response.status).to eq 200
      # Test the contents of table row with non-admin user
      row = Capybara.string(Capybara.string(response.body).find_css('tr').find { |tr| tr.text.include?(user.email) })
      expect(row).to have_css('a.btn-secondary', text: "Make user an administrator")
      expect(row).to have_css('a.btn-danger[data-confirm]', text: "Delete user")
    end

    it 'lets superadmins add/remove admin roles' do
      get "/spotlight/admin_users"
      patch "/spotlight/admin_users/#{user.id}"
      # Test that user is now a site admin
      expect(user.roles.where(resource: Spotlight::Site.first)[0].role).to eq 'admin'
      expect(flash[:notice]).to eq "Added user as an administrator"
      expect(response).to redirect_to("/spotlight/admin_users")

      # Remove the admin role
      get "/spotlight/admin_users"
      delete "/admin_users/remove_admin/#{user.id}"
      expect(user.roles.where(resource: Spotlight::Site.first)).not_to exist
      expect(flash[:notice]).to eq "User removed from site administrator role"
      expect(response).to redirect_to("/spotlight/admin_users")
      follow_redirect!

      # Test the contents of table row with non-admin user
      row = Capybara.string(Capybara.string(response.body).find_css('tr').find { |tr| tr.text.include?(user.email) })
      expect(row).to have_css('a.btn-secondary', text: "Make user an administrator")
      expect(row).to have_css('a.btn-danger[data-confirm]', text: "Delete user")
    end

    it 'lets superadmins delete users' do
      email = user.email
      get "/spotlight/admin_users"
      delete "/spotlight/admin_users/#{user.id}"
      # Test that user was deleted
      expect(User.where(email: email)).not_to exist
      # Test redirection and flash messages
      expect(flash[:notice]).to eq "User #{email} deleted"
      expect(response).to redirect_to("/spotlight/admin_users")
      # Test page contents
      follow_redirect!
      # Test that user is gone from the table
      expect(Capybara.string(response.body).find_css('tr').any? { |tr| tr.text.include?(email) }).to be false
    end
  end

end