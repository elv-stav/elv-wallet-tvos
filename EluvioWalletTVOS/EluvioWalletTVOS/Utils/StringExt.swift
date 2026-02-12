import UIKit

extension String: LocalizedError {
  public var errorDescription: String? {
    return self
  }
}

extension String {
  enum ExtendedEncoding {
    case hexadecimal
  }

  func ensuringSuffix(_ suffix: String) -> String {
    hasSuffix(suffix) ? self : self + suffix
  }

  func trim() -> String {
    return trimmingCharacters(in: .whitespacesAndNewlines)
  }

  var fixedBase64Format: Self {
    let offset = count % 4
    guard offset != 0 else { return trim() }
    return padding(toLength: count + 4 - offset, withPad: "=", startingAt: 0).trim()
  }

  func base64() -> String {
    let stringData = data(using: .utf8)!
    return stringData.base64EncodedString()
  }

  func fromBase64() -> String? {
    guard let data = Data(base64Encoded: self) else {
      return nil
    }

    return String(data: data, encoding: .utf8)
  }

  func jsonToDictionary() -> [String: Any]? {
    if let data = data(using: .utf8) {
      do {
        return try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any]
      } catch {
        print(error.localizedDescription)
      }
    }
    return nil
  }

  func data(using _: ExtendedEncoding) -> Data? {
    let hexStr = dropFirst(hasPrefix("0x") ? 2 : 0)

    guard hexStr.count % 2 == 0 else { return nil }

    var newData = Data(capacity: hexStr.count / 2)

    var indexIsEven = true
    for i in hexStr.indices {
      if indexIsEven {
        let byteRange = i...hexStr.index(after: i)
        guard let byte = UInt8(hexStr[byteRange], radix: 16) else { return nil }
        newData.append(byte)
      }
      indexIsEven.toggle()
    }
    return newData
  }

  public func replaceFirst(
    of pattern: String,
    with replacement: String
  ) -> String {
    if let range = range(of: pattern) {
      return replacingCharacters(in: range, with: replacement)
    } else {
      return self
    }
  }

  public func replaceAll(
    of pattern: String,
    with replacement: String,
    options _: NSRegularExpression.Options = []
  ) -> String {
    do {
      let regex = try NSRegularExpression(pattern: pattern, options: [])
      let range = NSRange(0..<utf16.count)
      return regex.stringByReplacingMatches(
        in: self, options: [],
        range: range, withTemplate: replacement)
    } catch {
      NSLog("replaceAll error: \(error)")
      return self
    }
  }

  func capitalizingFirstLetter() -> String {
    return prefix(1).capitalized + dropFirst()
  }

  mutating func capitalizeFirstLetter() {
    self = capitalizingFirstLetter()
  }

  func html2Attributed(fontScale: Double = 2.5) -> AttributedString {
    guard let data = data(using: String.Encoding.utf8) else {
      return ""
    }

    if let attr = try? NSMutableAttributedString(
      data: data,
      options: [
        .documentType: NSAttributedString.DocumentType.html,
        .characterEncoding: NSUTF8StringEncoding,
      ], documentAttributes: nil)
    {
      let range = NSRange(location: 0, length: attr.length)
      attr.enumerateAttribute(.font, in: range, options: .longestEffectiveRangeNotRequired) {
        attrib, range, _ in
        if let htmlFont = attrib as? UIFont {
          let traits = htmlFont.fontDescriptor.symbolicTraits
          var descrip = htmlFont.fontDescriptor.withFamily("Helvetica Neue")

          if (traits.rawValue & UIFontDescriptor.SymbolicTraits.traitBold.rawValue) != 0 {
            descrip = descrip.withSymbolicTraits(.traitBold)!
          }

          if (traits.rawValue & UIFontDescriptor.SymbolicTraits.traitItalic.rawValue) != 0 {
            descrip = descrip.withSymbolicTraits(.traitItalic)!
          }

          attr.addAttribute(
            .font, value: UIFont(descriptor: descrip, size: htmlFont.pointSize * fontScale),
            range: range)
        }
      }

      return AttributedString(attr)
    }

    return ""
  }
}
