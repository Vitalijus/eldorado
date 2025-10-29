require "nokogiri"
require "open-uri"

module Scrapers
  class BaseScraper
    def fetch_html(url)
      Nokogiri::HTML(URI.open(url))
    end
  end
end
