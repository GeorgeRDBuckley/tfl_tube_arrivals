require "rails_helper"

RSpec.describe TflService do
  describe ".arrivals" do
    it "return arrivals" do
      arrivals = TflService.arrivals("station_id")

      expect arrivals.to be_an(Array)
      expect(arrivals.length).to eq(5)
    end

    it "returns empty when no arrivals" do
      arrivals = TflService.arrivals("station_id")

      expect arrivals.to be_an(Array)
      expect(arrivals.length).to eq(0)
    end

    it "raises when API errors" do
      expect(TflService.arrivals("nonexistant_station_id")).to raise(TflService::Errors::StationNotFOund)
    end
  end
end