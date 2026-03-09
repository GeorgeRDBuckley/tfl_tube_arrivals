require "rails_helper"

RSpec.describe TflService do
  describe ".arrivals" do
    it "return arrivals" do
      stub_request(:get, "https://api.tfl.gov.uk/StopPoint/station_id/Arrivals").to_return(status: 200, body: file_fixture("arrivals.json").read)
      arrivals = TflService.arrivals(station_id: "station_id")

      expect(arrivals).to be_an(Hash)
      expect(arrivals.values).to all(be_an(Array))
      expect(arrivals.values.flatten).to all(be_an(Arrival))
      expect(arrivals.values.flatten.length).to eq(5)
    end

    it "groups arrivals by platform" do
      stub_request(:get, "https://api.tfl.gov.uk/StopPoint/station_id/Arrivals").to_return(status: 200, body: file_fixture("arrivals.json").read)
      arrivals = TflService.arrivals(station_id: "station_id")

      arrivals.each_value do |platform_arrivals|
        expect(platform_arrivals.map(&:platform).uniq.length).to eq(1)
      end
    end

    it "sorts arrivals by time to station within each platform" do
      stub_request(:get, "https://api.tfl.gov.uk/StopPoint/station_id/Arrivals").to_return(status: 200, body: file_fixture("arrivals.json").read)
      arrivals = TflService.arrivals(station_id: "station_id")

      arrivals.each_value do |platform_arrivals|
        times = platform_arrivals.map(&:time_to_station)
        expect(times).to eq(times.sort)
      end
    end

    it "returns empty when no arrivals" do
      stub_request(:get, "https://api.tfl.gov.uk/StopPoint/station_id/Arrivals").to_return(status: 200, body: [].to_json)

      arrivals = TflService.arrivals(station_id: "station_id")

      expect(arrivals).to eq({})
    end

    it "raise StationNotFoundError when no stations found" do
      stub_request(:get, "https://api.tfl.gov.uk/StopPoint/non_existant_station_id/Arrivals").to_return(status: 404, body: "Not Found")
      expect {
        TflService.arrivals(station_id: "non_existant_station_id")
      }.to raise_error(TflClient::NotFound)
    end

    it "raises ApiError when API errors" do
      stub_request(:get, "https://api.tfl.gov.uk/StopPoint/station_id/Arrivals").to_return(status: 503, body: "Service Unavailable")

      expect {
        TflService.arrivals(station_id: "station_id")
      }.to raise_error(TflClient::ApiError)
    end
  end

  describe ".station" do
    it "returns station with name" do
      stub_request(:get, "https://api.tfl.gov.uk/StopPoint/station_id").to_return(status: 200, body: { "commonName" => "Piccadilly Circus Underground Station" }.to_json)
      station = TflService.station(station_id: "station_id")

      expect(station.name).to eq("Piccadilly Circus Underground Station")
    end

    it "raises NotFound for invalid station" do
      stub_request(:get, "https://api.tfl.gov.uk/StopPoint/invalid_id").to_return(status: 404, body: "Not Found")

      expect {
        TflService.station(station_id: "invalid_id")
      }.to raise_error(TflClient::NotFound)
    end
  end
end
