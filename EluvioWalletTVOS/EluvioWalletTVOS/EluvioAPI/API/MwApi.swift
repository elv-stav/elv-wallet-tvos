import Alamofire

enum MwApi {
  static func getProperties() async -> [MediaProperty] {
    var result = await AF.request(
      "https://host-76-74-29-8.contentfabric.io/as/mw/properties"
    )
    .serializingDecodable(MediaPropertiesResponse.self)
    .result
    switch result {
    case .success(let value):
      return value.contents
    case .failure(let error):
      debugPrint("Error fetching properties")
      return []
    }
  }
}
