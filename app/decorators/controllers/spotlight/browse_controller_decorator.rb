module Spotlight
  module BrowseControllerDecorator
    extend ActiveSupport::Concern

    prepended do
      bot_challenge only: :show
    end


  end
end
Spotlight::BrowseController.prepend(Spotlight::BrowseControllerDecorator)