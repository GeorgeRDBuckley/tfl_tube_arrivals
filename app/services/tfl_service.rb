require 'net/http'

class TflService
  class StationNotFoundError < StandardError; end
  class ApiError < StandardError; end

  BASE_URL = "https://api.tfl.gov.uk"

  def self.arrivals(station_id:)
    uri = URI("#{BASE_URL}/StopPoint/#{station_id}/Arrivals")
    res = Net::HTTP.get_response(uri)

    case res
    when Net::HTTPSuccess
      JSON.parse(res.body)
    when Net::HTTPNotFound
      raise StationNotFoundError, "No station found for ID: #{station_id}"
    else
      raise ApiError, "TfL API returned #{res.code}: #{res.message}"
    end
  end
end