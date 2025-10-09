# frozen_string_literal: true

require 'faraday'
require 'erb'
require 'yaml'

raw_yaml = ERB.new(File.read(Rails.root.join('config', 'external_api_details.yml'))).result
THIRD_PARTY_CONFIG = YAML.safe_load(raw_yaml, aliases: true)['third_party']

# Weather API connection
WEATHER_API_CONN = Faraday.new(url: THIRD_PARTY_CONFIG['weather']['base_url']) do |f|
  f.request :json
  f.response :json, content_type: /\bjson$/
  f.adapter Faraday.default_adapter
end

# Geocoder API connection
GEOCODER_API_CONN = Faraday.new(url: THIRD_PARTY_CONFIG['geocode']['base_url']) do |f|
  f.request :url_encoded
  f.response :json, content_type: /\bjson$/
  f.adapter Faraday.default_adapter
end
