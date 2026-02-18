//
//  MediaPropertyViewModel.swift
//  EluvioWalletTVOS
//
//  Created by Wayne Tran on 2024-06-13.
//

import Foundation
import SwiftyJSON

struct MediaPropertyViewModel: Identifiable, Codable, Equatable, Hashable {
  var id: String = UUID().uuidString
  var title: String = ""
  var name: String = ""
  var descriptionRichText: AttributedString = ""
  var description: String = ""
  var image: String = ""
  var backgroundImage: String = ""
  var login: JSON? = nil
  var logo: String = ""
  var logoAlt: String = ""
  var position: String = ""
  var sections: [String] = []
  var permissions: PermissionsDto? = nil
  var main_page: MediaPropertyPage? = nil
  var permission_auth_state: JSON? = nil
  var purchaseImage: String = ""
  var hasAuth: Bool = false
  var model: MediaProperty

  var startScreenImage: String = ""
  var startScreenBackground: String = ""

  static func == (lhs: MediaPropertyViewModel, rhs: MediaPropertyViewModel) -> Bool {
    return lhs.id == rhs.id
  }

  func hash(into hasher: inout Hasher) {
    hasher.combine(id)
  }

  static func create(mediaProperty: MediaProperty) -> MediaPropertyViewModel {
    var image = ""

    // debugPrint("Fabric: ", fabric)
    // debugPrint("image: ", mediaProperty.image)
    do {
      image = try getUrlFromLink(link: mediaProperty.image)
    } catch {
      // print("Could not create image URL \(error)")
    }

    var startScreenImage = ""
    do {
      startScreenImage = try getUrlFromLink(link: mediaProperty.start_screen_logo)
    } catch {}

    var startScreenBackground = ""
    do {
      startScreenBackground = try getUrlFromLink(link: mediaProperty.start_screen_background)
    } catch {}

    var backgroundImage = ""
    do {
      backgroundImage = try getUrlFromLink(link: mediaProperty.image_tv)
    } catch {}

    var purchaseImage = ""
    do {
      purchaseImage = try getUrlFromLink(
        link: mediaProperty.purchase_settings?["background_tv"])
    } catch {}

    if purchaseImage.isEmpty {
      purchaseImage = backgroundImage
    } else {
      // debugPrint("Found purchaseImage ", purchaseImage)
    }

    var logo = ""
    do {
      logo = try getUrlFromLink(link: mediaProperty.main_page?.layout?["logo"])
    } catch {
      // print("Could not create image URL \(error)")
    }

    var sections: [String] = []

    do {
      let sec = mediaProperty.main_page?.layout?["sections"].arrayValue ?? []
      for s in sec {
        sections.append(s.stringValue)
      }
    }

    return MediaPropertyViewModel(
      id: mediaProperty.id ?? UUID().uuidString,
      title: mediaProperty.title ?? mediaProperty.page_title ?? "",
      name: mediaProperty.name ?? "",
      descriptionRichText: mediaProperty.main_page?.layout?["description_rich_text"].stringValue
        .html2Attributed() ?? "",
      description: mediaProperty.main_page?.layout?["description_text"].stringValue ?? "",
      image: image,
      backgroundImage: backgroundImage,
      login: mediaProperty.login,
      logo: logo,
      logoAlt: mediaProperty.main_page?.layout?["logo_alt"].stringValue ?? "",
      position: mediaProperty.main_page?.layout?["position"].stringValue ?? "",
      sections: sections,
      permissions: mediaProperty.permissions,
      main_page: mediaProperty.main_page,
      permission_auth_state: mediaProperty.permission_auth_state,
      purchaseImage: purchaseImage,
      hasAuth: true,  // assuem yes for now. original code: fabric.checkPropertyAuthState(property: mediaProperty),
      model: mediaProperty,
      startScreenImage: startScreenImage,
      startScreenBackground: startScreenBackground
    )
  }
}

// Simplified copy of the version from Fabric.swift, to remove dependencies on Fabric.
// Temporary until we find a better place.
private func getUrlFromLink(link: JSON?) throws -> String {
  guard let link = link else {
    throw FabricError.badInput("getUrlFromLink: Link is nil")
  }

  if link.isEmpty {
    throw FabricError.badInput("getUrlFromLink: Link is nil")
  }

  var path = link["/"].stringValue
  var hash = ""

  if hash.isEmpty {
    hash = link["."]["source"].stringValue
  }

  if hash.isEmpty {
    hash = link["."]["container"].stringValue
  }

  if hash.isEmpty {
    hash = link["sources"]["default"]["."]["container"].stringValue
  }

  if hash.isEmpty {
    throw FabricError.badInput("getUrlFromLink: Could not find hash")
  }

  if path.isEmpty {
    debugPrint("searching sources.default for link path")
    path = link["sources"]["default"]["/"].stringValue
  }

  if path.isEmpty {
    throw FabricError.badInput("getUrlFromLink: Could not find path")
  }

  if path.hasPrefix("/qfab") {
    hash = ""
    path = path.replaceFirst(of: "/qfab", with: "")
  }

  path = NSString.path(withComponents: ["q", hash, path])

  var urlString = FabricConfigStore.shared.fabricBaseUrl

  guard let url = URL(string: urlString) else {
    throw FabricError.invalidURL("\(urlString)")
  }

  var pathComponents = url.pathComponents
  pathComponents.append(path)
  path = NSString.path(withComponents: pathComponents)

  var components = URLComponents()
  components.scheme = url.scheme
  components.host = url.host
  components.path = path

  var queryItems: [URLQueryItem] = []
  let auth = AccountStore.shared.bestToken
  queryItems.append(URLQueryItem(name: "authorization", value: auth))

  components.queryItems = queryItems

  guard let newUrl = components.url else {
    throw FabricError.badInput("getUrlFromLink: Could not get url from components. Link: \(link)")
  }

  return newUrl.standardized.absoluteString
}
