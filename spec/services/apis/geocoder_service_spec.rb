# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Apis::GeocoderService do
  let(:client) { instance_double(Faraday::Connection) }
  let(:service) { described_class.new(client: client, api_key: 'geo123') }

  describe '#fetch_coordinates' do
    context 'when API returns results' do
      let(:response_body) do
        {
          'results' => [
            {
              'geometry' => { 'lat' => 17.385, 'lng' => 78.4867 },
              'components' => { 'postcode' => '500081' }
            }
          ]
        }
      end

      let(:response) { instance_double(Faraday::Response, success?: true, body: response_body) }

      it 'returns [lat, lng, zip]' do
        allow(client).to receive(:get).and_return(response)

        lat, lng, zip = service.fetch_coordinates('Hyderabad, India')
        expect(lat).to eq(17.385)
        expect(lng).to eq(78.4867)
        expect(zip).to eq('500081')
      end
    end

    context 'when API returns no results' do
      let(:response) { instance_double(Faraday::Response, success?: true, body: { 'results' => [] }) }

      it 'raises GeocoderError' do
        allow(client).to receive(:get).and_return(response)

        expect { service.fetch_coordinates('Nowhere') }.to raise_error(Apis::GeocoderService::GeocoderError)
      end
    end

    context 'when API returns failure status' do
      let(:response) { instance_double(Faraday::Response, success?: false, status: 500) }

      it 'raises GeocoderError' do
        allow(client).to receive(:get).and_return(response)

        expect { service.fetch_coordinates('Hyderabad') }.to raise_error(
          Apis::GeocoderService::GeocoderError, /Geocoding API failed/
        )
      end
    end

    context 'when connection fails' do
      it 'raises GeocoderError' do
        allow(client).to receive(:get).and_raise(Faraday::ConnectionFailed.new('Connection failed'))

        expect { service.fetch_coordinates('Hyderabad') }.to raise_error(
          Apis::GeocoderService::GeocoderError, /Connection failed/
        )
      end
    end
  end
end
