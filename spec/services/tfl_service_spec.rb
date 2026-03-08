require "rails_helper"

RSpec.describe TflService do
  describe ".arrivals" do
    it "return arrivals" do
      stub_request(:get, "https://api.tfl.gov.uk/StopPoint/station_id/Arrivals").to_return(status: 200, body: file_fixture("arrivals.json").read)
      arrivals = TflService.arrivals(station_id: "station_id")

      expect(arrivals).to be_an(Array)
      expect(arrivals.length).to eq(5)
      expect(arrivals.first).to be_an(Arrival)
    end

    it "returns empty when no arrivals" do
      stub_request(:get, "https://api.tfl.gov.uk/StopPoint/station_id/Arrivals").to_return(status: 200, body: [].to_json)

      arrivals = TflService.arrivals(station_id: "station_id")

      expect(arrivals.length).to eq(0)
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
end