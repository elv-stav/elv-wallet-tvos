//
//  MediaPropertyViewModel.swift
//  EluvioWalletTVOS
//
//  Created by Wayne Tran on 2024-06-13.
//

import Foundation
import SwiftyJSON

struct MediaPropertyViewModel: Identifiable, Decodable, Equatable, Hashable {
  var id: String = UUID().uuidString
  var title: String = ""
  var name: String = ""
  var descriptionRichText: AttributedString = ""
  var description: String = ""
  var image: String = ""
  var backgroundImage: String = ""
  var login: LoginInfo? = nil
  var logoAlt: String = ""
  var position: String = ""
  var sections: [String] = []
  var permissions: PermissionsDto? = nil
  var main_page: MediaPropertyPage? = nil
  var permission_auth_state: PermissionStateMap? = nil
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
    let image = mediaProperty.image?.url ?? ""

    let startScreenImage = mediaProperty.start_screen_logo?.url ?? ""

    let startScreenBackground = mediaProperty.start_screen_background?.url ?? ""

    let backgroundImage = mediaProperty.image_tv?.url ?? ""

    var purchaseImage = mediaProperty.purchase_settings?.background_tv?.url ?? ""

    if purchaseImage.isEmpty {
      purchaseImage = backgroundImage
    }

    let sections: [String] =
      mediaProperty.main_page?.layout?["sections"].arrayValue.map { $0.stringValue } ?? []

    return MediaPropertyViewModel(
      id: mediaProperty.id,
      title: mediaProperty.title ?? mediaProperty.page_title ?? "",
      name: mediaProperty.name ?? "",
      descriptionRichText: mediaProperty.main_page?.layout?["description_rich_text"].stringValue
        .html2Attributed() ?? "",
      description: mediaProperty.main_page?.layout?["description_text"].stringValue ?? "",
      image: image,
      backgroundImage: backgroundImage,
      login: mediaProperty.login,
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
