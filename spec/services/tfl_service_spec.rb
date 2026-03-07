require "rails_helper"

RSpec.describe TflService do
  describe ".arrivals" do
    it "return arrivals" do
      stub_request(:get, "https://api.tfl.gov.uk/StopPoint/station_id/Arrivals").to_return(status: 200, body: [
        {
          "id": "string",
          "operationType": 0,
          "vehicleId": "string",
          "naptanId": "string",
          "stationName": "string",
          "lineId": "string",
          "lineName": "string",
          "platformName": "string",
          "direction": "string",
          "bearing": "string",
          "destinationNaptanId": "string",
          "destinationName": "string",
          "timestamp": "string",
          "timeToStation": 0,
          "currentLocation": "string",
          "towards": "string",
          "expectedArrival": "string",
          "timeToLive": "string",
          "modeName": "string",
          "timing": {
            "countdownServerAdjustment": "string",
            "source": "string",
            "insert": "string",
            "read": "string",
            "sent": "string",
            "received": "string"
          }
        }
      ].to_json)
      arrivals = TflService.arrivals(station_id: "station_id")

      expect(arrivals).to be_an(Array)
      expect(arrivals.length).to eq(1)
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
      }.to raise_error(TflService::StationNotFoundError)
    end

    it "raises ApiError when API errors" do
      stub_request(:get, "https://api.tfl.gov.uk/StopPoint/station_id/Arrivals").to_return(status: 503, body: "Service Unavailable")

      expect {
        TflService.arrivals(station_id: "station_id")
      }.to raise_error(TflService::ApiError)
    end
  end
end