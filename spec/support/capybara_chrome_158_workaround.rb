# frozen_string_literal: true

# Chrome 158 rejects the wildcard origin that Capybara 3.40.0 uses when
# clearing browser storage during Selenium session reset.
module ClearStorageWithoutWildcardOrigin
  private

    def execute_cdp(command, params = {})
      return super unless command == "Storage.clearDataForOrigin" && params[:origin] == "*"

      storage_types = params[:storageTypes].to_s.split(",")
      super("Network.clearBrowserCookies") if storage_types.delete("cookies")

      origin = Capybara.current_session.server&.base_url
      return unless origin && storage_types.any?

      super(command, params.merge(origin: origin, storageTypes: storage_types.join(",")))
    end
end

if Gem.loaded_specs["capybara"]&.version == Gem::Version.new("3.40.0")
  Capybara::Selenium::Driver::ChromeDriver.prepend(ClearStorageWithoutWildcardOrigin)
end
