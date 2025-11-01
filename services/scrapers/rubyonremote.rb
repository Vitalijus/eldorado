# scrape_ror_jobs.rb
require 'nokogiri'
require 'httparty'
require 'uri'
require 'set'
require 'csv'
require 'pry'

class RubyOnRemote
  MAX_DEPTH = 1 # limit recursion depth
  MAX_PAGES = 50 # to avoid infinite crawl

  def initialize(base_url, keyword = "Ruby on Rails")
    @base_url = base_url
    @keyword = keyword
    @visited = Set.new # Set gives you fast lookup and uniqueness automatically.
    @matched_links = []
  end

  def start
    crawl_page(@base_url, 0)
    output_file
  end

  private

  def crawl_page(url, depth)
    return if stop_crawling?(url, depth)

    puts "🔍 Crawling: #{url}"
    @visited << url

    begin
      response = HTTParty.get(url, timeout: 10)
      return unless response.code == 200

      doc = Nokogiri::HTML(response.body)

      # Find and collect matching links
      doc.css('a[href], h1').each do |item|
        binding.pry
        href = item['href']
        h1 = item['h1']
        next unless href

        job_url = make_job_url(href, url)
        job_title =

        @matched_links << { job_url: job_url, job_title: "Rails" }
        # text = link.text.strip

        # if related_to_keyword?(text, href)
        #   binding.pry
        #   @matched_links << { text: text, url: absolute_url }
        # end

        # Recursively crawl other links (light depth)
        crawl_page(absolute_url, depth + 1) if depth < MAX_DEPTH
      end
    rescue StandardError => e
      puts "⚠️ Error on #{url}: #{e.message}"
    end
  end

  def stop_crawling?(url, depth)
    @visited.include?(url) || depth > MAX_DEPTH || @visited.size >= MAX_PAGES
  end

  def related_to_keyword?(text, href)
    [text, href].any? { |s| s&.match?(/ruby[\s-]?on[\s-]?rails/i) }
  end

  def make_job_url(href, base)
    URI.join(base, href).to_s rescue href
  end

  def output_file
    puts "\n✅ Found #{@matched_links.size} links."
    headers = ["CompanyName", "City", "Country", "JobBoard", "JobTitle", "ProgrammingLanguage", "Framework", "OtherTech", "JobUrl"]

    begin
      CSV.open("csv/remoteonrails.csv", "w", write_headers: true, headers: headers) do |csv|
        @matched_links.each do |url|
          # binding.pry
          #
          # response = HTTParty.get(url, timeout: 10)
          # return unless response.code == 200
          #
          # doc = Nokogiri::HTML(response.body)
          #
          # # Find and collect matching job tiles
          # doc.css('h1').each do |tag|
          #   doc.css('h1').text
          # end
        end
      end

      puts "💾 Saved to CSV file"
    rescue StandardError => e
      puts "Failed to save to CSV file: #{e.message}"
    end
  end
end

# Example usage:
# You can replace this URL with any job board (e.g., indeed, stackoverflow, etc.)
j = RubyOnRemote.new("https://rubyonremote.com").start
p j
