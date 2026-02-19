import Foundation
import SwiftyJSON

extension MediaPropertyPage: Codable {
  enum CodingKeys: String, CodingKey {
    case id, label, layout, permissions, slug, sections
  }

  convenience init(from decoder: Decoder) throws {
    self.init()
    let container = try decoder.container(keyedBy: CodingKeys.self)
    id = try container.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
    label = try container.decodeIfPresent(String.self, forKey: .label)
    layout = try container.decodeIfPresent(JSON.self, forKey: .layout)
    permissions = try container.decodeIfPresent(PermissionsDto.self, forKey: .permissions)
    slug = try container.decodeIfPresent(String.self, forKey: .slug)
    sections = try container.decodeIfPresent([String].self, forKey: .sections)
  }

  func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encodeIfPresent(id, forKey: .id)
    try container.encodeIfPresent(label, forKey: .label)
    try container.encodeIfPresent(layout, forKey: .layout)
    try container.encodeIfPresent(permissions, forKey: .permissions)
    try container.encodeIfPresent(slug, forKey: .slug)
    try container.encodeIfPresent(sections, forKey: .sections)
  }
}
