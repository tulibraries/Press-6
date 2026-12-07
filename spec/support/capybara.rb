# frozen_string_literal: true

require "capybara/cuprite"

Capybara.javascript_driver = :cuprite
Capybara.default_max_wait_time = 5

# Set HEADLESS=false to watch the browser locally; SLOWMO (seconds) slows each step.
Capybara.register_driver :cuprite do |app|
  Capybara::Cuprite::Driver.new(
    app,
    process_timeout: 20,
    timeout: 10,
    window_size: [ 1200, 800 ],
    headless: ENV["HEADLESS"] != "false",
    slowmo: ENV["SLOWMO"]&.to_f
  )
end
