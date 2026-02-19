import Foundation
import SwiftyJSON

extension MediaPropertyPage: Decodable {
  enum CodingKeys: String, CodingKey {
    case id, label, layout, permissions, slug, sections
  }

  convenience init(from decoder: Decoder) throws {
    self.init()
    let container = try decoder.container(keyedBy: CodingKeys.self)
    id = try container.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
    layout = try container.decodeIfPresent(JSON.self, forKey: .layout)
    permissions = try container.decodeIfPresent(PermissionsDto.self, forKey: .permissions)
    label = try container.decodeIfPresent(String.self, forKey: .label)
    sections = try container.decodeIfPresent([String].self, forKey: .sections)
  }

}
