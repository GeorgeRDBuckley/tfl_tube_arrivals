require "rails_helper"

RSpec.describe Arrival do
  describe ".from_api" do
    it "transforms TfL data into Arrival model" do
      data = {
        "id" => "1"
      }
      arrival = Arrival.from_api(data)
      
      expect(arrival.id).to eq("1")
    end
  end
end