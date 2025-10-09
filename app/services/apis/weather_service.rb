# frozen_string_literal: true

require 'json'

module Apis
  class WeatherService
    class WeatherError < StandardError; end

    CACHE_EXPIRY = 30.minutes

    def initialize(weather_client: WEATHER_API_CONN, geocoder_service: Apis::GeocoderService.new, redis_client: $redis)
      @weather_client = weather_client
      @geocoder_service = geocoder_service
      @redis = redis_client
      @weather_api_key = THIRD_PARTY_CONFIG['weather']['api_key']
    end

    # Public method: fetch weather for address or zip
    def call(address: nil, zip: nil)
      zip = zip.presence
      cached = fetch_from_cache(zip)
      return cached if cached

      lat, lng, detected_zip = geocode(address.presence || zip.to_s)
      zip ||= detected_zip

      cached = fetch_from_cache(zip)
      return cached if cached

      data = fetch_weather(lat, lng)
      data[:zip] = zip
      data[:from_cache] = false

      cache_result(zip, data) if zip.present?
      data
    rescue => e
      Rails.logger.error("WeatherService error: #{e.message}")
      { error: e.message }
    end

    private

    def cache_key(zip)
      "weather:zip:#{zip}"
    end

    def fetch_from_cache(zip)
      return unless zip.present?
      cached = @redis.get(cache_key(zip))
      return unless cached
      data = JSON.parse(cached, symbolize_names: true)
      data[:from_cache] = true
      data
    end

    def cache_result(zip, data)
      @redis.setex(cache_key(zip), CACHE_EXPIRY.to_i, data.to_json)
    end

    # Geocode address using GeocodeService
    def geocode(query)
      @geocoder_service.fetch_coordinates(query)
    end

    # Fetch weather using OpenWeatherMap API
    def fetch_weather(lat, lng)
      response = @weather_client.get('', {
        lat: lat,
        lon: lng,
        appid: @weather_api_key,
        units: 'metric',
        exclude: 'minutely,alerts'
      })

      raise WeatherError, "Weather API failed: #{response.status}" unless response.success?

      body = response.body
      {
        lat: lat,
        lon: lng,
        temperature: body.dig('main', 'temp'),
        feels_like: body.dig('main', 'feels_like'),
        humidity: body.dig('main', 'humidity'),
        temp_min: body.dig('main', 'temp_min'),
        temp_max: body.dig('main', 'temp_max'),
        description: body.dig('weather', 0, 'description')
      }
    end
  end
end
