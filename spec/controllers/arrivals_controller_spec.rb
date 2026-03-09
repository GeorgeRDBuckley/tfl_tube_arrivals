require "rails_helper"

RSpec.describe ArrivalsController, type: :request do
  before do
    stub_request(:get, "https://api.tfl.gov.uk/StopPoint/940GZZLUGPS").to_return(status: 200, body: { "commonName" => "Piccadilly Circus Underground Station" }.to_json)
    stub_request(:get, "https://api.tfl.gov.uk/StopPoint/940GZZLUGPS/Arrivals").to_return(status: 200, body: file_fixture("arrivals.json").read)
  end

  describe "GET /" do
    it "returns success" do
      get "/"

      expect(response).to have_http_status(:ok)
    end

    it "displays station name" do
      get "/"

      expect(response.body).to include("Piccadilly Circus Underground Station")
    end

    it "displays platform tabs" do
      get "/"

      expect(response.body).to include("govuk-tabs")
    end

    it "handles empty results" do
      stub_request(:get, "https://api.tfl.gov.uk/StopPoint/940GZZLUGPS/Arrivals").to_return(body: [].to_json)

      get "/"

      expect(response.body).to_not include("govuk-tabs")
      expect(response.body).to include("There are no arrivals at this station right now.")
    end

    it "handles API failure" do
      stub_request(:get, "https://api.tfl.gov.uk/StopPoint/940GZZLUGPS").to_return(status: 503, body: "Service Unavailable")

      expect {
        get "/"
      }.to raise_error(TflClient::ApiError)
    end
  end
end
