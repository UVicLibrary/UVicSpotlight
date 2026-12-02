# frozen_string_literal: true

module Spotlight
  module AdminUsersControllerDecorator

    # OVERRIDE Spotlight v.4.7.1: Delete user record from the database,
    # instead of deleting a user's site role without deleting the record.
    # Deleting admin role without deleting user has been changed to
    # a #remove_admin method and route.
    def destroy
      authorize! :manage, User
      email = user.email
      if user.destroy!
        flash[:notice] = t('.success', email: email)
      else
        flash[:error] = t('.error', email: email)
      end
      redirect_to spotlight.admin_users_path
    end

    def remove_admin
      authorize! :manage, User
      if user.roles.where(resource: @site).first.destroy
        flash[:notice] = t('.success')
      else
        flash[:error] = t('.error')
      end
      redirect_to spotlight.admin_users_path
    end

    private

    def user
      @user ||= Spotlight::Engine.user_class.find(params[:id])
    end

  end
end
Spotlight::AdminUsersController.prepend(Spotlight::AdminUsersControllerDecorator)