# frozen_string_literal: true
require 'pry';
module Apis
  class GeocoderService
    class GeocoderError < StandardError; end

    def initialize(client: GEOCODER_API_CONN, api_key: THIRD_PARTY_CONFIG['geocode']['api_key'])
      @client = client
      @api_key = api_key
    end

    # Returns [lat, lng, zip]
    def fetch_coordinates(query)
      params = { q: query, key: @api_key, limit: 1 }
      Rails.logger.info("api url: #{@client.url_prefix} with params: #{params}")
      Rails.logger.info("api key: #{@api_key.to_s.strip.empty? ? 'MISSING' : 'PRESENT'}")
      response = @client.get('', params)
      raise GeocoderError, "Geocoding API failed: #{response.status}" unless response.success?

      results = response.body['results']
      if results && results.any?
        location = results.first['geometry']
        zip = results.first.dig('components', 'postcode')
        [location['lat'], location['lng'], zip]
      else
        raise GeocoderError, "No geocoding results for query: #{query}"
      end
    rescue Faraday::ConnectionFailed => e
      raise GeocoderError, "Geocoding connection failed: #{e.message}"
    end
  end
end
