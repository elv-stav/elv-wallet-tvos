//
//  MockFabric.swift
//  EluvioWalletTVOS
//
//  Mock implementation of FabricDataSource for UI testing.
//  Returns data from JSON files for fast, reliable tests.
//

import Foundation
import SwiftyJSON

class MockFabric: Fabric {

  override func connect(network: String = "", token: String = "") async throws {
    debugPrint("MockFabric: skipping connection")
    // No-op for mock - we don't need real connections
  }

  override func getProperties(
    includePublic: Bool = false,
    noCache: Bool = false,
    noAuth: Bool = false,
    newFetch: Bool = false,
    devMode: Bool = false,
    properties: [String]? = nil
  ) async throws -> [MediaProperty] {
    debugPrint("MockFabric: returning mock properties")
    return MockData.properties
  }

  override func getProperty(
    property: String,
    noCache: Bool = false,
    newFetch: Bool = false
  ) async throws -> MediaProperty? {
    debugPrint("MockFabric: returning mock property for \(property)")
    return MockData.property(id: property)
  }

  override func getPropertyPage(
    propertyId: String,
    pageId: String
  ) async throws -> MediaPropertyPage? {
    debugPrint("MockFabric: returning mock page for \(propertyId)")
    return MockData.property(id: propertyId)?.main_page
  }

  override func getPropertyPageSections(
    property: String,
    page: String,
    noCache: Bool = false,
    newFetch: Bool = false
  ) async throws -> [MediaPropertySection] {
    debugPrint("MockFabric: returning mock sections")
    return MockData.sections
  }

  override func getPropertyPermissions(
    propertyId: String,
    noCache: Bool = true
  ) async throws -> JSON {
    debugPrint("MockFabric: returning mock permissions")
    return JSON(["permission_auth_state": [:]])
  }

  override func getUrlFromLink(
    link: JSON?,
    baseUrl: String? = nil,
    params: [JSON]? = [],
    includeAuth: Bool? = true,
    resolveHeaders: Bool? = false,
    staticUrl: Bool = false,
    hash: String = ""
  ) throws -> String {
    // Build placeholder URL from mock data structure
    let color = link?["color"].stringValue ?? "1a1a2e"
    let text = link?["text"].stringValue ?? "Mock"
    let encodedText = text.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? text
    return "https://placehold.co/400x600/\(color)/ffffff.png?text=\(encodedText)"
  }

  override func getMediaItem(mediaId: String) -> MediaPropertySectionMediaItem? {
    debugPrint("MockFabric: returning mock media item for \(mediaId)")
    // Return a basic mock media item
    var item = MediaPropertySectionMediaItem()
    item.id = mediaId
    item.title = "Mock Media \(mediaId)"
    item.media_type = "video"
    return item
  }

  override func getSectionItem(sectionId: String, sectionItemId: String) -> MediaPropertySectionItem? {
    debugPrint("MockFabric: returning mock section item for \(sectionItemId)")
    // Find the item in mock sections
    for section in MockData.sections {
      if section.id == sectionId {
        if let content = section.content {
          for item in content {
            if item.id == sectionItemId {
              return item
            }
          }
        }
      }
    }
    // If not found by section, search all sections
    for section in MockData.sections {
      if let content = section.content {
        for item in content {
          if item.id == sectionItemId {
            return item
          }
        }
      }
    }
    return nil
  }

  override func resolveContentPermission(
    propertyId: String,
    pageId: String = "",
    sectionId: String = "",
    sectionItemId: String = "",
    mediaCollectionId: String = "",
    mediaListId: String = "",
    mediaItemId: String = "",
    permissionAuthState: JSON = JSON(),
    isSearch: Bool = false
  ) async throws -> ResolvedPermission {
    debugPrint("MockFabric: returning authorized permission")
    // Return authorized permission so content is visible
    return ResolvedPermission()
  }
}
