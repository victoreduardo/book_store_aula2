require_relative "boot"
require "rails/all"

Bundler.require(*Rails.groups)

module Bookstore
  class Application < Rails::Application
    config.load_defaults 7.1
    config.api_only = false
    config.time_zone = "Brasilia"
  end
end
