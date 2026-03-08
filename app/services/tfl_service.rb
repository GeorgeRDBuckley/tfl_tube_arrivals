require 'net/http'

class TflService
  def self.arrivals(station_id:)
    arrivals_data = TflClient.get("/StopPoint/#{station_id}/Arrivals")
    arrivals_data.map { |data| Arrival.from_api(data) }
  end
end