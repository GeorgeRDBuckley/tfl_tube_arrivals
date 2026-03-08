class Arrival
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :id, :string

  def self.from_api(data)
    new(
      id: data["id"]
    )
  end
end