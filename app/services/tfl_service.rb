require "net/http"
require "ostruct"

class TflService
  def self.arrivals(station_id:)
    arrivals_data = TflClient.get("/StopPoint/#{station_id}/Arrivals")
    arrivals_data.map! { |data| Arrival.from_api(data) }

    arrivals_data.sort_by(&:time_to_station).group_by(&:platform)
  end

  def self.station(station_id:)
    station_data = TflClient.get("/StopPoint/#{station_id}")
    ::OpenStruct.new(name: station_data["commonName"])
  end
end
