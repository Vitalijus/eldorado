# scrape_ror_jobs.rb
require 'nokogiri'
require 'httparty'
require 'uri'
require 'set'

class JobScraper
  MAX_DEPTH = 2 # limit recursion depth
  MAX_PAGES = 50 # to avoid infinite crawl

  def initialize(base_url, keyword = "Ruby on Rails")
    @base_url = base_url
    @keyword = keyword
    @visited = Set.new
    @matched_links = []
  end

  def start
    crawl_page(@base_url, 0)
    save_results
  end

  private

  def crawl_page(url, depth)
    return if @visited.include?(url) || depth > MAX_DEPTH || @visited.size >= MAX_PAGES

    puts "🔍 Crawling: #{url}"
    @visited << url

    begin
      response = HTTParty.get(url, timeout: 10)
      return unless response.code == 200

      doc = Nokogiri::HTML(response.body)

      # Find and collect matching links
      doc.css('a[href]').each do |link|
        href = link['href']
        next unless href

        absolute_url = make_absolute_url(href, url)
        text = link.text.strip

        if related_to_keyword?(text, href)
          @matched_links << { text: text, url: absolute_url }
        end

        # Recursively crawl other links (light depth)
        crawl_page(absolute_url, depth + 1) if depth < MAX_DEPTH
      end
    rescue => e
      puts "⚠️ Error on #{url}: #{e.message}"
    end
  end

  def related_to_keyword?(text, href)
    [text, href].any? { |s| s&.match?(/ruby[\s-]?on[\s-]?rails/i) }
  end

  def make_absolute_url(href, base)
    URI.join(base, href).to_s rescue href
  end

  def save_results
    puts "\n✅ Found #{@matched_links.size} links related to '#{@keyword}'"
    File.open("ror_links.txt", "w") do |f|
      @matched_links.each do |link|
        f.puts("#{link[:text]} - #{link[:url]}")
      end
    end
    puts "💾 Saved to ror_links.txt"
  end
end

# Example usage:
# You can replace this URL with any job board (e.g., indeed, stackoverflow, etc.)
j = JobScraper.new("https://rubyonremote.com").start
p j
