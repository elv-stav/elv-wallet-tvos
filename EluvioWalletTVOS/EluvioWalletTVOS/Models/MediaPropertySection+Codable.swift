import Foundation
import SwiftyJSON

extension MediaPropertySection: Decodable {
  enum CodingKeys: String, CodingKey {
    case id, content, description, authorized, display, label, permissions, type, hero_items, sections
  }

  convenience init(from decoder: Decoder) throws {
    self.init()
    let container = try decoder.container(keyedBy: CodingKeys.self)
    id = try container.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
    content = try container.decodeIfPresent([MediaPropertySectionItem].self, forKey: .content) ?? []
    description = try container.decodeIfPresent(String.self, forKey: .description)
    authorized = try container.decodeIfPresent(Bool.self, forKey: .authorized)
    display = try container.decodeIfPresent(DisplaySettings.self, forKey: .display)
    label = try container.decodeIfPresent(String.self, forKey: .label)
    permissions = try container.decodeIfPresent(PermissionsDto.self, forKey: .permissions)
    type = try container.decodeIfPresent(String.self, forKey: .type)
    hero_items = try container.decodeIfPresent(JSON.self, forKey: .hero_items)
    sections = try container.decodeIfPresent([String].self, forKey: .sections)
  }

}
