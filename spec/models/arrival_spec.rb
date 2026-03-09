require "rails_helper"

RSpec.describe Arrival do
  describe ".from_api" do
    let(:data) { JSON.parse(file_fixture("arrivals.json").read).first }

    it "transforms TfL data into Arrival model" do
      arrival = Arrival.from_api(data)

      expect(arrival.line_name).to eq("Central")
      expect(arrival.platform).to eq("Eastbound - Platform 2")
      expect(arrival.destination_name).to eq("Epping Underground Station")
      expect(arrival.time_to_station).to eq(5)
      expect(arrival.current_location).to eq("Between Stratford and Leyton")
      expect(arrival.arrival_time).to eq("09:08")
    end

    it "rounds down below half a minute" do
      data["timeToStation"] = 70
      arrival = Arrival.from_api(data)
      expect(arrival.time_to_station).to eq(1)
    end

    it "rounds up at half a minute" do
      data["timeToStation"] = 90
      arrival = Arrival.from_api(data)
      expect(arrival.time_to_station).to eq(2)
    end

    it "returns zero for under 30 seconds" do
      data["timeToStation"] = 10
      arrival = Arrival.from_api(data)
      expect(arrival.time_to_station).to eq(0)
    end
  end

  it "displays 'Due' when time is zero" do
    arrival = Arrival.new(time_to_station: 0)
    expect(arrival.display_time).to eq("Due")
  end

  it "displays minutes when time is positive" do
    arrival = Arrival.new(time_to_station: 3)
    expect(arrival.display_time).to eq("3 mins")
  end
end
