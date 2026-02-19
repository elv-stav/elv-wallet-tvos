//
//  MediaPropertyModel.swift
//  EluvioWalletTVOS
//
//  Created by Wayne Tran on 2024-06-10.
//

import Foundation
import SwiftyJSON

struct MediaPropertiesResponse: Codable {
  var contents: [MediaProperty] = []
  var paging: ResponsePaging = .init()
}

struct ResponsePaging: Codable {
  var start: Int = 0
  var limit: Int = 0
  var total: Int = 0
}

class MediaProperty: Codable, Identifiable, Hashable, Permissionable {
  var associated_marketplaces: [AssociatedMarketplaces]?
  var tv_header_logo: ImageLink?
  var header_logo: ImageLink?
  var id: String = ""
  var image: ImageLink?
  var image_tv: ImageLink?
  var start_screen_logo: ImageLink?
  var start_screen_background: ImageLink?
  var login: LoginInfo?
  var name: String?
  var title: String?
  var page_title: String?
  var parent_id: String?
  var main_page: MediaPropertyPage?
  var media_catalogs: [String]?
  var page_ids: [String]?
  var permission_auth_state: PermissionStateMap?
  var permission_sets: [String]?
  var permissions: PermissionsDto?
  // Set on the client
  var resolvedPermissions: ResolvedPermission?
  var permissionChildren: [any Permissionable] { [main_page].compactMap { $0 } }
  var require_login: Bool?
  var slug: String?
  var sections: [String: MediaPropertySection]?
  var purchase_settings: PurchaseSettings?
  var subproperties: [String]?
  var tenant: TenantDto?
  var property_selection: JSON?
  var domain: JSON?

  static func == (lhs: MediaProperty, rhs: MediaProperty) -> Bool {
    return lhs.id == rhs.id
  }

  func hash(into hasher: inout Hasher) {
    hasher.combine(id)
  }
}

struct PurchaseSettings: Codable {
  var background_tv: ImageLink?
}

enum PermissionBehavior: String, Codable, Hashable {
  case hide = "hide"
  case disable = "disable"
  case showPurchase = "show_purchase"
  case showIfUnauthorized = "show_if_unauthorized"
  case showAlternativePage = "show_alternate_page"
  // Server didn't return a response we recognized (usually "")
  case undefined

  init(from decoder: Decoder) throws {
    let value = try decoder.singleValueContainer().decode(String.self)
    self = PermissionBehavior(rawValue: value) ?? .undefined
  }
}
struct PermissionsDto: Codable, Hashable {
  // Permission items required to access this object.
  var permission_item_ids: [String]?

  // Content permissions, trickles down to children.
  var behavior: PermissionBehavior?
  var alternate_page_id: String?
  var secondary_market_purchase_option: String?

  // Only applies to Pages
  var page_permissions: [String]?
  var page_permissions_behavior: PermissionBehavior?
  var page_permissions_alternate_page_id: String?
  var page_permissions_secondary_market_purchase_option: String?

  // Only applies to Properties
  var property_permissions: [String]?
  var property_permissions_behavior: PermissionBehavior?
  var property_permissions_alternate_page_id: String?
  var property_permissions_secondary_market_purchase_option: String?

  // Search results permission behavior
  var search_permissions_behavior: PermissionBehavior?
  var search_permissions_alternate_page_id: String?
  var search_permissions_secondary_market_purchase_option: String?
}

struct AssociatedMarketplaces: Codable {
  var marketplace_id: String
  var marketplace_slug: String
  var tenant_slug: String
}

final class MediaPropertyPage: Permissionable {
  var id: String? = UUID().uuidString
  var label: String?
  var layout: JSON?
  var permissions: PermissionsDto?
  var resolvedPermissions: ResolvedPermission?
  // Sections aren't directly connected to the object, so stop propagation here.
  var permissionChildren: [any Permissionable] { [] }
  var slug: String?
  var sections: [String]?
}

struct MediaPropertySectionsResponse: Codable {
  var contents: [MediaPropertySection] = []
  var paging: ResponsePaging = .init()
  var metadata: JSON?
}

struct MediaPropertyItemsResponse: Codable {
  var contents: [MediaPropertySectionMediaItem] = []
  var paging: ResponsePaging = .init()
}

struct MediaPropertySection: Codable, Identifiable, Hashable {
  var id: String = UUID().uuidString
  var content: [MediaPropertySectionItem]? = []
  var description: String?
  var authorized: Bool?
  var display: DisplaySettings?
  var label: String?
  var permissions: PermissionsDto?
  var type: String?
  var hero_items: JSON?
  var sections: [String]?
  var resolvedPermission: ResolvedPermission? = nil

  var displayLimit: Int {
    display?.display_limit ?? 0
  }

  var displayTitle: String {
    display?.title ?? ""
  }

  var displaySubtitle: String {
    display?.subtitle ?? ""
  }

  var displayJustification: String {
    display?.justification ?? ""
  }

  static func == (lhs: MediaPropertySection, rhs: MediaPropertySection) -> Bool {
    return lhs.id == rhs.id
  }

  func hash(into hasher: inout Hasher) {
    hasher.combine(id)
  }

  init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    id = try container.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
    content = try container.decodeIfPresent([MediaPropertySectionItem].self, forKey: .content) ?? []
    description = try container.decodeIfPresent(String.self, forKey: .description) ?? ""
    display = try container.decodeIfPresent(DisplaySettings.self, forKey: .display) ?? nil
    label = try container.decodeIfPresent(String.self, forKey: .label) ?? ""
    permissions = try container.decodeIfPresent(PermissionsDto.self, forKey: .permissions) ?? nil
    type = try container.decodeIfPresent(String.self, forKey: .type) ?? ""
    hero_items = try container.decodeIfPresent(JSON.self, forKey: .hero_items) ?? nil
    sections = try container.decodeIfPresent([String].self, forKey: .sections) ?? nil
  }
}

struct MediaPropertySectionItem: Codable, Identifiable, Hashable {
  var id: String? = UUID().uuidString
  var banner_image: ImageLink?
  var banner_image_mobile: ImageLink?
  var media_id: String? = UUID().uuidString
  var media_type: String?
  var type: String?
  var media: MediaPropertySectionMediaItem?
  var description: String?
  var disabled: Bool? = false
  var display: DisplaySettings?
  var label: String?
  var expand: Bool?
  var use_media_settings: Bool? = false
  var subproperty_id: String?
  var subproperty_page_id: String?
  var permissions: PermissionsDto?
  var page_id: String?
  var url: String?
  var resolvedPermission: ResolvedPermission? = nil

  func getBannerUrl() -> String {
    return banner_image?.url ?? ""
  }

  static func == (lhs: MediaPropertySectionItem, rhs: MediaPropertySectionItem) -> Bool {
    return lhs.id == rhs.id
  }

  func hash(into hasher: inout Hasher) {
    hasher.combine(id)
  }
}

var debugTimeStatus = false
var debugStartDate = Date() + 4 * 60
var debugStreamStartDate = Date() + 3 * 60
var debugEndDate = Date() + 5 * 60

struct MediaPropertySectionMediaItem: Codable, Identifiable, Hashable {
  var id: String? = UUID().uuidString
  var catalog_title: String? = ""
  var description: String? = ""
  var description_rich_text: String? = ""
  var controls: String? = ""
  var viewed_settings: JSON?
  var tags: [JSON]?
  var end_time: String? = ""
  var offerings: [String]? = []
  var start_time: String? = ""
  var stream_start_time: String? = ""
  var label: String? = ""
  var live_video: Bool? = false
  var gallery: [GalleryItem]? = nil
  var headers: [String]? = nil
  var media: [String]? = nil
  var media_lists: [String]?  // This is an array of media items but the item's media field is a list of strings?
  var media_catalog_id: String? = ""
  var media_file: JSON?
  var media_link: JSON?
  var media_type: String? = ""
  var poster_image: JSON?
  var thumbnail_image_square: ImageLink?
  var thumbnail_image_portrait: ImageLink?
  var thumbnail_image_landscape: ImageLink?
  var title: String? = ""
  var subtitle: String? = ""
  var type: String? = ""
  var icons: [JSON]? = nil
  var `public`: Bool? = nil
  var permissions: JSON? = nil

  var resolvedPermission: ResolvedPermission? = nil

  func thumbnail() -> String {
    let url =
      thumbnail_image_square?.url
      ?? thumbnail_image_portrait?.url
      ?? thumbnail_image_landscape?.url
      ?? ""
    if !url.isEmpty {
      return url + "&width=400"
    }

    return ""
  }

  var startDate: Date? {
    if debugTimeStatus {
      return debugStartDate
    }

    if let startTime = start_time {
      return parseDateString(startTime)
    }

    if let startTime = stream_start_time {
      return parseDateString(startTime)
    }

    return nil
  }

  var streamStartDate: Date? {
    if debugTimeStatus {
      return debugStreamStartDate
    }

    if var startTime = stream_start_time {
      return parseDateString(startTime)
    }
    return startDate
  }

  var endDate: Date? {
    if debugTimeStatus {
      return debugEndDate
    }

    return parseDateString(end_time ?? "")
  }

  var startDateTimeString: String {
    let df = DateFormatter()
    df.dateFormat = "MM.d 'at' hh:mm a"
    df.amSymbol = "AM"
    df.pmSymbol = "PM"

    return df.string(from: startDate ?? Date())
  }

  var streamStartDateTimeString: String {
    let df = DateFormatter()
    df.dateFormat = "MMM d 'at' hh:mm a"
    df.amSymbol = "AM"
    df.pmSymbol = "PM"

    return df.string(from: streamStartDate ?? Date())
  }

  var timeUntilStart: String {
    if isUpcoming {
      let formatter = DateComponentsFormatter()
      formatter.unitsStyle = .positional
      formatter.allowedUnits = [.hour, .minute, .second]
      formatter.zeroFormattingBehavior = .pad

      if let date = startDate {
        let remainingTime: TimeInterval = date.timeIntervalSince(Date())
        return formatter.string(from: remainingTime) ?? ""
      }
    }

    return ""
  }

  var timeUntilStartLong: String {
    if isUpcoming {
      if let date = startDate {
        let remainingTime: TimeInterval = date.timeIntervalSince(Date())

        let formatter = DateComponentsFormatter()
        formatter.unitsStyle = .full

        if remainingTime >= 60 * 60 * 24 {
          formatter.allowedUnits = [.day, .hour, .minute, .second]
        } else if remainingTime >= 60 * 60 {
          formatter.allowedUnits = [.hour, .minute, .second]
        } else if remainingTime >= 60 {
          formatter.allowedUnits = [.second, .minute]
        } else {
          formatter.allowedUnits = [.second]
        }

        formatter.zeroFormattingBehavior = .pad

        return formatter.string(from: remainingTime) ?? " "
      }
    }

    return ""
  }

  var hasStarted: Bool {
    return !isUpcoming
  }

  var hasEnded: Bool {
    if let endDate = endDate {
      return endDate < Date()
    }
    return false
  }

  var isUpcoming: Bool {
    if hasEnded {
      // debugPrint("isUpcoming, already ended")
      return false
    }

    if let date = streamStartDate {
      // debugPrint("isUpcoming ", date > Date())
      return date > Date()
    }

    if let date = startDate {
      // debugPrint("isUpcoming ", date > Date())
      return date > Date()
    }

    return false
  }

  var currentlyLive: Bool {
    if let live = live_video {
      if !isUpcoming && live && hasStarted && !hasEnded {
        return true
      }
    }

    return false
  }

  static func == (lhs: MediaPropertySectionMediaItem, rhs: MediaPropertySectionMediaItem) -> Bool {
    return lhs.id == rhs.id
  }

  func hash(into hasher: inout Hasher) {
    hasher.combine(id)
  }
}

struct TenantDto: Codable {
  var tenant_id: String
  var tenant_iten: String?
}

struct LoginInfo: Codable {
  var settings: LoginSettings?
  var styling: LoginStyling?
}

struct LoginSettings: Codable {
  var use_auth0: Bool?
  var disable_login: Bool?
  var auth0_domain: String?

  var disable_third_party_login: Bool?

  // Deprecated. This field should no longer be considered
  var provider: String?

  // Deprecated
  var auth0_native_client_id: String?
}

struct LoginStyling: Codable {
  var background_image_tv: ImageLink?
  var background_image_desktop: ImageLink?

  var logo_tv: ImageLink?
  var logo: ImageLink?
}
