class TflClient
  class NotFound < StandardError; end
  class ApiError < StandardError; end

  BASE_URL = "https://api.tfl.gov.uk"

  def self.get(path)
    uri = URI("#{BASE_URL}#{path}")
    res = Net::HTTP.get_response(uri)

    case res
    when Net::HTTPSuccess
      JSON.parse(res.body)
    when Net::HTTPNotFound
      raise NotFound, "Not Found"
    else
      raise ApiError, "TfL API returned #{res.code}: #{res.message}"
    end
  end
end
