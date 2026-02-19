import Foundation
import SwiftyJSON

extension MediaPropertySectionMediaItem: Decodable {
  enum CodingKeys: String, CodingKey {
    case id, catalog_title, description, description_rich_text, controls
    case viewed_settings, tags, end_time, offerings, start_time, stream_start_time
    case label, live_video, gallery, headers, media, media_lists, media_catalog_id
    case media_file, media_link, media_type, poster_image
    case thumbnail_image_square, thumbnail_image_portrait, thumbnail_image_landscape
    case title, subtitle, type, icons
    case `public`, permissions
  }

  convenience init(from decoder: Decoder) throws {
    self.init()
    let container = try decoder.container(keyedBy: CodingKeys.self)
    id = try container.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
    catalog_title = try container.decodeIfPresent(String.self, forKey: .catalog_title)
    description = try container.decodeIfPresent(String.self, forKey: .description)
    description_rich_text = try container.decodeIfPresent(String.self, forKey: .description_rich_text)
    controls = try container.decodeIfPresent(String.self, forKey: .controls)
    viewed_settings = try container.decodeIfPresent(JSON.self, forKey: .viewed_settings)
    tags = try container.decodeIfPresent([JSON].self, forKey: .tags)
    end_time = try container.decodeIfPresent(String.self, forKey: .end_time)
    offerings = try container.decodeIfPresent([String].self, forKey: .offerings)
    start_time = try container.decodeIfPresent(String.self, forKey: .start_time)
    stream_start_time = try container.decodeIfPresent(String.self, forKey: .stream_start_time)
    label = try container.decodeIfPresent(String.self, forKey: .label)
    live_video = try container.decodeIfPresent(Bool.self, forKey: .live_video)
    gallery = try container.decodeIfPresent([GalleryItem].self, forKey: .gallery)
    headers = try container.decodeIfPresent([String].self, forKey: .headers)
    media = try container.decodeIfPresent([String].self, forKey: .media)
    media_lists = try container.decodeIfPresent([String].self, forKey: .media_lists)
    media_catalog_id = try container.decodeIfPresent(String.self, forKey: .media_catalog_id)
    media_file = try container.decodeIfPresent(JSON.self, forKey: .media_file)
    media_link = try container.decodeIfPresent(JSON.self, forKey: .media_link)
    media_type = try container.decodeIfPresent(String.self, forKey: .media_type)
    poster_image = try container.decodeIfPresent(JSON.self, forKey: .poster_image)
    thumbnail_image_square = try container.decodeIfPresent(ImageLink.self, forKey: .thumbnail_image_square)
    thumbnail_image_portrait = try container.decodeIfPresent(ImageLink.self, forKey: .thumbnail_image_portrait)
    thumbnail_image_landscape = try container.decodeIfPresent(ImageLink.self, forKey: .thumbnail_image_landscape)
    title = try container.decodeIfPresent(String.self, forKey: .title)
    subtitle = try container.decodeIfPresent(String.self, forKey: .subtitle)
    type = try container.decodeIfPresent(String.self, forKey: .type)
    icons = try container.decodeIfPresent([JSON].self, forKey: .icons)
    self.public = try container.decodeIfPresent(Bool.self, forKey: .public)

    // Keep the original JSON for legacy Fabric.swift code
    legacy_permissions = try container.decodeIfPresent(JSON.self, forKey: .permissions)

    // Normalize media permissions from [{permission_item_id: "..."}] to PermissionsDto.
    // The server uses a different format for media items than for other entities.
    let rawPermissions = try container.decodeIfPresent([RawMediaPermission].self, forKey: .permissions)
    if self.public != true, let rawPerms = rawPermissions {
      let ids = rawPerms.compactMap { $0.permission_item_id }
      // Add a dummy empty-string permission ID so private items are unauthorized by default.
      // Having any real authorized ID still grants access (calcAuthorized uses `contains`).
      permissions = PermissionsDto(permission_item_ids: ids + [""])
    }
  }
}

/// Raw server format for media item permissions.
private struct RawMediaPermission: Codable {
  var permission_item_id: String?
}
