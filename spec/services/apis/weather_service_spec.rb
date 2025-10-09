# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Apis::WeatherService do
  let(:redis) { MockRedis.new }
  let(:weather_client) { instance_double(Faraday::Connection) }
  let(:geocode_service) { instance_double(Apis::GeocoderService) }

  before do
    stub_const('THIRD_PARTY_CONFIG', {
      'weather' => { 'api_key' => 'weather123' },
      'geocode' => { 'api_key' => 'geo123' }
    })
  end

  let(:service) { described_class.new(weather_client: weather_client, geocode_service: geocode_service, redis_client: redis) }

  describe '#call' do
    context 'when data is cached for the ZIP' do
      it 'returns cached data with from_cache = true' do
        cached_data = { temperature: 25, zip: '500081' }.to_json
        redis.set('weather:zip:500081', cached_data)

        result = service.call(address: 'Hyderabad', zip: '500081')

        expect(result[:temperature]).to eq(25)
        expect(result[:from_cache]).to be(true)
      end
    end

    context 'when data is not cached' do
      let(:lat) { 17.4 }
      let(:lng) { 78.4 }
      let(:zip) { '500081' }

      let(:weather_response) do
        instance_double(Faraday::Response, success?: true, body: {
          'timezone' => 'Asia/Kolkata',
          'main' => { 'temp' => 30, 'feels_like' => 32, 'humidity' => 60, 'temp_min' => 28, 'temp_max' => 34 },
          'weather' => [{ 'description' => 'clear sky' }]
        })
      end

      before do
        # Mock GeocoderService.fetch_coordinates to return [lat, lng, zip]
        allow(geocode_service).to receive(:fetch_coordinates).with('Hyderabad, India').and_return([lat, lng, zip])
        allow(weather_client).to receive(:get).and_return(weather_response)
      end

      it 'fetches from APIs, caches, and returns parsed data' do
        result = service.call(address: 'Hyderabad, India')

        expect(result[:temperature]).to eq(30)
        expect(result[:description]).to eq('clear sky')
        expect(result[:from_cache]).to be(false)
        expect(redis.get('weather:zip:500081')).not_to be_nil
      end
    end

    context 'when geocoding API fails' do
      it 'returns an error hash' do
        allow(geocode_service).to receive(:fetch_coordinates).and_raise(Apis::GeocoderService::GeocoderError.new('No results'))

        result = service.call(address: 'Nowhere City')
        expect(result[:error]).to include('No results')
      end
    end

    context 'when weather API fails' do
      before do
        allow(geocode_service).to receive(:fetch_coordinates).and_return([17, 78, '500081'])
      end

      it 'returns an error hash' do
        allow(weather_client).to receive(:get).and_return(
          instance_double(Faraday::Response, success?: false, status: 403)
        )

        result = service.call(address: 'Hyderabad, India')
        expect(result[:error]).to include('Weather API failed')
      end
    end
  end
end
