import Observation

@Observable
class PropertyStore {
  static let shared = PropertyStore()

  // Cache of "discoverable" Properties - those returned in the normal /properties call
  var properties: [MediaPropertyViewModel] = []

  // Properties that were fetched by the client, but aren't in the Discover page
  private var undiscoverableProperties: [String: MediaPropertyViewModel] = [:]

  private init() {}

  func fetchProperties(includePublic: Bool = true) async {
    do {
      let response: MediaPropertiesResponse = try await NetworkManager.shared
        .request("mw/properties?include_public=\(includePublic)")

      resolvePermissions(properties: response.contents)

      properties = response.contents.map { MediaPropertyViewModel.create(mediaProperty: $0) }
    } catch {
      print("Error loading properties \(error)")
    }
  }

  func resolvePermissions(properties: [MediaProperty]) {
    properties.forEach {
      PermissionResolver.resolvePermissions($0, permissionStates: $0.permission_auth_state ?? [:])
    }
  }

  func fetchProperty(id: String) async {
    do {
      let response: MediaProperty = try await NetworkManager.shared.request("mw/properties/\(id)")
      debugPrint("Fetched single property: \(id)")
      resolvePermissions(properties: [response])
      let property = MediaPropertyViewModel.create(mediaProperty: response)

      if let index = properties.firstIndex(where: { $0.id == id }) {
        properties[index] = property
      } else {
        // Property doesn't exist in "Discover" page, cache separately
        undiscoverableProperties[id] = property
      }
    } catch {
      print("Error loading property \(id)")
    }
  }

  func getProperty(id: String) -> MediaPropertyViewModel? {
    // Given the amount of Properties we are dealing with (sub 100), iterating like this should be
    // pretty fast and we don't need to bother with a hashmap for quick lookups by id
    return properties.first { $0.id == id } ?? undiscoverableProperties[id]
  }

  //  func getProperties(
  //    includePublic: Bool,
  //    noCache: Bool = false,
  //    noAuth: Bool = false,
  //    newFetch: Bool = true,
  //    devMode: Bool = false,
  //    properties: [String]? = nil
  //  ) async throws -> [MediaProperty] {
  //    debugPrint(
  //      "Fabric getProperties includingPublic \(includePublic) noCache \(noCache) noAuth \(noAuth) newFetch \(newFetch)"
  //    )
  //
  //    if noCache || newFetch || mediaProperties.isEmpty {
  //      var response = MediaPropertiesResponse()
  //      if let allowedProperties = properties {
  //        if !allowedProperties.isEmpty {
  //          for propertyId in allowedProperties {
  //            if let prop = try await getProperty(property: propertyId, noCache: true, newFetch: true)
  //            {
  //              response.contents.insert(prop, at: 0)
  //              debugPrint("added allowed prop ", prop.title)
  //            }
  //          }
  //
  //          return response.contents
  //        }
  //      }
  //
  //      response = try await getProperties(
  //        includePublic: includePublic,
  //        noCache: noCache,
  //        accessCode: noAuth ? "" : fabricToken)
  //
  //      if noAuth == false, !fabricToken.isEmpty {
  //        try cacheMediaProperties(properties: response)
  //      }
  //      return response.contents
  //    }
  //
  //    return mediaProperties.contents
  //  }
  //
  //    func getProperties(
  //      includePublic: Bool = true, noCache: Bool = false, accessCode: String,
  //      parameters: [String: String] = [:]
  //    ) async throws -> MediaPropertiesResponse {
  //      // var result : MediaPropertiesResponse = try loadJsonFile("properties.json")
  //      return try await withCheckedThrowingContinuation { continuation in
  //        do {
  //          var endpoint = try self.getAuthEndpoint()
  //          endpoint = endpoint.appending("/mw/properties")
  //          endpoint = endpoint.appending("?limit=100")
  //          if environment != .prod {
  //            endpoint = endpoint.appending("&env=\(environment)")
  //          }
  //
  //          endpoint = endpoint.appending("&include_public=\(includePublic ? "true" : "false")")
  //
  //          if noCache {
  //            endpoint = endpoint.appending("&no_cache=true")
  //          }
  //
  //          print("getProperties Request: \(endpoint)")
  //          // print("Params: \(parameters)")
  //          let headers: HTTPHeaders = [
  //            "Authorization": "Bearer \(accessCode)",
  //            "Accept": "application/json",
  //          ]
  //          // print("Headers: \(headers)")
  //
  //          AF.request(
  //            endpoint, parameters: parameters, encoding: URLEncoding.default, headers: headers
  //          )
  //          .debugLog()
  //          .responseDecodable(of: MediaPropertiesResponse.self) { response in
  //            var respJSON = JSON()
  //            do {
  //              respJSON = try JSON(data: response.data ?? Data())
  //            } catch {}
  //
  //            switch response.result {
  //            case let .success(result):
  //              if respJSON["errors"].exists() {
  //                continuation.resume(
  //                  throwing: FabricError.apiError(
  //                    code: response.response?.statusCode ?? 0,
  //                    response: respJSON, error: FabricError.unexpectedResponse("")))
  //              } else {
  //                continuation.resume(returning: result)
  //              }
  //
  //            case let .failure(error):
  //              // print("Get properties error: \(error)")
  //              var respJSON = JSON()
  //              do {
  //                respJSON = try JSON(data: response.data ?? Data())
  //              } catch {}
  //              continuation.resume(
  //                throwing: FabricError.apiError(
  //                  code: response.response?.statusCode ?? 0,
  //                  response: respJSON, error: error))
  //            }
  //          }
  //        } catch {
  //          continuation.resume(throwing: error)
  //        }
  //      }
  //    }
}
