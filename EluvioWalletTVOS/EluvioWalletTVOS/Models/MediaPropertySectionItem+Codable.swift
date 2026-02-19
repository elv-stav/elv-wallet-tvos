import Foundation

extension MediaPropertySectionItem: Decodable {
  enum CodingKeys: String, CodingKey {
    case id, banner_image, banner_image_mobile, media_id, media_type, type, media
    case description, disabled, display, label, expand, use_media_settings
    case subproperty_id, subproperty_page_id, permissions, page_id, url
  }

  convenience init(from decoder: Decoder) throws {
    self.init()
    let container = try decoder.container(keyedBy: CodingKeys.self)
    id = try container.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
    banner_image = try container.decodeIfPresent(ImageLink.self, forKey: .banner_image)
    banner_image_mobile = try container.decodeIfPresent(ImageLink.self, forKey: .banner_image_mobile)
    media_id = try container.decodeIfPresent(String.self, forKey: .media_id)
    media_type = try container.decodeIfPresent(String.self, forKey: .media_type)
    type = try container.decodeIfPresent(String.self, forKey: .type)
    media = try container.decodeIfPresent(MediaPropertySectionMediaItem.self, forKey: .media)
    description = try container.decodeIfPresent(String.self, forKey: .description)
    disabled = try container.decodeIfPresent(Bool.self, forKey: .disabled)
    display = try container.decodeIfPresent(DisplaySettings.self, forKey: .display)
    label = try container.decodeIfPresent(String.self, forKey: .label)
    expand = try container.decodeIfPresent(Bool.self, forKey: .expand)
    use_media_settings = try container.decodeIfPresent(Bool.self, forKey: .use_media_settings)
    subproperty_id = try container.decodeIfPresent(String.self, forKey: .subproperty_id)
    subproperty_page_id = try container.decodeIfPresent(String.self, forKey: .subproperty_page_id)
    permissions = try container.decodeIfPresent(PermissionsDto.self, forKey: .permissions)
    page_id = try container.decodeIfPresent(String.self, forKey: .page_id)
    url = try container.decodeIfPresent(String.self, forKey: .url)
  }

}
