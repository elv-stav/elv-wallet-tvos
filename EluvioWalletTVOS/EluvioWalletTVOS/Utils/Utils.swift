//
//  Utils.swift
//  Utils
//
//  Created by Wayne Tran on 2021-09-27.
//

import AVFoundation
import Alamofire
import Base58Swift
import CryptoKit
import Foundation
import SwiftyJSON
import VarInt

let BundleVersion: String =
  Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
let BundleBuild: String = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? ""

extension UnsignedInteger where Self: CVarArg {
  var hexa: String {
    .init(format: "%ll*0x", bitWidth / 4, self)
  }
}

extension DataProtocol {
  var sha256Digest: SHA256Digest {
    SHA256.hash(data: self)
  }

  var sha256Data: Data {
    .init(sha256Digest)
  }

  var sha256Hexa: String {
    sha256Digest.map(\.hexa).joined()
  }
}

extension SHA256Digest {
  var data: Data {
    .init(self)
  }

  var hexa: String {
    map(\.hexa).joined()
  }
}

extension StringProtocol {
  var data: Data {
    .init(utf8)
  }

  var sha256Digest: SHA256Digest {
    data.sha256Digest
  }

  var sha256Data: Data {
    data.sha256Data
  }

  var sha256Hexa: String {
    data.sha256Hexa
  }
}

extension Encodable {
  /// Converting object to postable JSON
  func toJSONString(_ encoder: JSONEncoder = JSONEncoder()) -> String {
    do {
      let jsonData = try encoder.encode(self)
      let json = String(data: jsonData, encoding: String.Encoding.utf8)
      return json ?? ""
    } catch {
      return ""
    }
  }
}

extension URL {
  public var queryParameters: [String: String]? {
    guard
      let components = URLComponents(url: self, resolvingAgainstBaseURL: true),
      let queryItems = components.queryItems
    else { return nil }
    return queryItems.reduce(into: [String: String]()) { result, item in
      result[item.name] = item.value
    }
  }
}

func FormatAddress(address: String) -> String {
  if address.isEmpty {
    return address
  }

  var formatted = address.trim()
  if !formatted.starts(with: "0x") {
    formatted = "0x".appending(formatted)
  }

  return formatted.lowercased()
}

func loadJsonFile<T: Decodable>(_ filename: String) throws -> T {
  let data: Data

  guard let file = Bundle.main.url(forResource: filename, withExtension: nil)
  else {
    throw "Couldn't find \(filename) in main bundle."
  }

  do {
    data = try Data(contentsOf: file)
  } catch {
    throw "Couldn't load \(filename) from main bundle:\n\(error)"
  }

  do {
    let decoder = JSONDecoder()
    return try decoder.decode(T.self, from: data)
  } catch {
    throw "Couldn't parse \(filename) as \(T.self):\n\(error)"
  }
}

func loadJsonFileFatal<T: Decodable>(_ filename: String) -> T {
  do {
    return try loadJsonFile(filename)
  } catch {
    fatalError(error.localizedDescription)
  }
}

func HexToBytes(_ string: String) -> [UInt8]? {
  var str = string

  if string.hasPrefix("0x") {
    str = String(string.dropFirst(2))
  }

  if str.isEmpty {
    print("Error: Length == 0")
    return nil
  }

  return str.hexaBytes
}

func Hash(_ string: String) -> String {
  SHA256.hash(data: string.data(using: .utf8)!).hexa
}

extension StringProtocol {
  var hexaData: Data {
    .init(hexa)
  }

  var hexaBytes: [UInt8] {
    .init(hexa)
  }

  private var hexa: UnfoldSequence<UInt8, Index> {
    sequence(state: startIndex) { startIndex in
      guard startIndex < self.endIndex else { return nil }
      let endIndex = self.index(startIndex, offsetBy: 2, limitedBy: self.endIndex) ?? self.endIndex
      defer { startIndex = endIndex }
      return UInt8(self[startIndex..<endIndex], radix: 16)
    }
  }
}

extension Data {
  struct HexEncodingOptions: OptionSet {
    let rawValue: Int
    static let upperCase = HexEncodingOptions(rawValue: 1 << 0)
  }

  func hexEncodedString(options: HexEncodingOptions = []) -> String {
    let format = options.contains(.upperCase) ? "%02hhX" : "%02hhx"
    return "0x\(map { String(format: format, $0) }.joined())"
  }

  var prettyPrintedJSONString: NSString? {  // NSString gives us a nice sanitized debugDescription
    guard let object = try? JSONSerialization.jsonObject(with: self, options: []),
      let data = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted]),
      let prettyPrintedString = NSString(data: data, encoding: String.Encoding.utf8.rawValue)
    else { return nil }

    return prettyPrintedString
  }
}

func addressToId(prefix: String, address: String) throws -> String {
  guard let bytes = HexToBytes(address) else {
    throw FabricError.badInput("addressToId: could not get bytes from address \(address)")
  }

  let encoded = Base58.base58Encode(bytes)

  return "\(prefix)\(encoded)"
}

extension Date {
  var now: Int64 {
    Int64((timeIntervalSince1970 * 1000.0).rounded())
  }

  init(milliseconds: Int64) {
    self = Date(timeIntervalSince1970: TimeInterval(milliseconds) / 1000)
  }
}

func FindContentHash(uri: String) -> String? {
  guard let url = URL(string: uri) else {
    return nil
  }
  for component in url.pathComponents {
    if component.hasPrefix("hq__") {
      return component
    }
  }

  // try searching params (for embed
  do {
    let regexp = try Regex("hq__[^&/]+")
    if let result = uri.firstMatch(of: regexp) {
      print(result.output)
      if let sub = result.output[0].substring {
        return String(sub)
      }
    }
  } catch {
    print("Error in FindContentHash ", uri)
  }

  return nil
}

extension NSNotification {
  static let LoggedOut = Notification.Name("LoggedOut")
}

extension String: ParameterEncoding {
  public func encode(_ urlRequest: URLRequestConvertible, with _: Parameters?) throws -> URLRequest
  {
    var request = try urlRequest.asURLRequest()
    request.httpBody = data(using: .utf8, allowLossyConversion: false)
    return request
  }
}

extension Request {
  public func debugLog() -> Self {
    #if DEBUG
      cURLDescription(calling: { curl in
        debugPrint("=======================================")
        print(curl)
        debugPrint("=======================================")
      })
    #endif
    return self
  }
}

extension RangeReplaceableCollection where Element: Equatable {
  @discardableResult
  mutating func appendIfNotContains(_ element: Element) -> (
    appended: Bool, memberAfterAppend: Element
  ) {
    if let index = firstIndex(of: element) {
      return (false, self[index])
    } else {
      append(element)
      return (true, element)
    }
  }

  func unique() -> [Element] where Element: Equatable {
    var newArray: [Element] = []
    for i in self {
      if !newArray.contains(i) {
        newArray.append(i)
      }
    }
    return newArray
  }

  func group<Discrimininator: Hashable>(by discriminator: (Element) -> (Discrimininator))
    -> [Discrimininator: [Element]]
  {
    var result = [Discrimininator: [Element]]()
    for element in self {
      let key = discriminator(element)
      var array = result[key] ?? [Element]()
      array.append(element)
      result[key] = array
    }

    return result
  }
}

extension URL {
  func valueOf(_ queryParameterName: String) -> String? {
    guard let url = URLComponents(string: absoluteString) else { return nil }
    return url.queryItems?.first(where: { $0.name == queryParameterName })?.value
  }
}

extension AVPlayer {
  func addProgressObserver(intervalSeconds: Double = 5, action: @escaping ((Double) -> Void)) -> Any
  {
    return addPeriodicTimeObserver(
      forInterval: CMTime(value: Int64(intervalSeconds * 1000), timescale: 1000), queue: .main,
      using: { time in
        if let duration = self.currentItem?.duration {
          let duration = CMTimeGetSeconds(duration)
          let time = CMTimeGetSeconds(time)
          let progress = (time / duration)
          action(progress)
        }
      })
  }
}

extension Double {
  func asTimeString(style: DateComponentsFormatter.UnitsStyle) -> String {
    let formatter = DateComponentsFormatter()
    formatter.allowedUnits = [.hour, .minute, .second, .nanosecond]
    formatter.unitsStyle = style
    return formatter.string(from: self) ?? ""
  }
}

extension Int64 {
  var msToSeconds: Double {
    Double(self) / 1000
  }
}

extension TimeInterval {
  var hourMinuteSecond: String {
    String(format: "%d:%02d:%02d", hour, minute, second)
  }

  var hourMinuteSecondMS: String {
    String(format: "%d:%02d:%02d.%03d", hour, minute, second, millisecond)
  }

  var minuteSecondMS: String {
    String(format: "%d:%02d.%03d", minute, second, millisecond)
  }

  var hour: Int {
    Int((self / 3600).truncatingRemainder(dividingBy: 3600))
  }

  var minute: Int {
    Int((self / 60).truncatingRemainder(dividingBy: 60))
  }

  var second: Int {
    Int(truncatingRemainder(dividingBy: 60))
  }

  var millisecond: Int {
    Int((self * 1000).truncatingRemainder(dividingBy: 1000))
  }
}

/// DecodeVersionHash: (versionHash) => {
///   if(!(versionHash.startsWith("hq__") || versionHash.startsWith("tq__"))) {
///     throw new Error(`Invalid version hash: "${versionHash}"`);
///   }
///
///   versionHash = versionHash.slice(4);
///
///   // Decode base58 payload
///   let bytes = Utils.FromB58(versionHash);
///
///   // Remove 32 byte SHA256 digest
///   const digestBytes = bytes.slice(0, 32);
///   const digest = digestBytes.toString("hex");
///   bytes = bytes.slice(32);
///
///   // Determine size of varint content size
///   let sizeLength = 0;
///   while(bytes[sizeLength] >= 128) {
///     sizeLength++;
///   }
///   sizeLength++;
///
///   // Remove size
///   const sizeBytes = bytes.slice(0, sizeLength);
///   const size = VarInt.decode(sizeBytes);
///   bytes = bytes.slice(sizeLength);
///
///   // Remaining bytes is object ID
///   const objectId = "iq__" + Utils.B58(bytes);
///
///   // Part hash is B58 encoded version hash without the ID
///   const partHash = "hqp_" + Utils.B58(Buffer.concat([digestBytes, sizeBytes]));
///
///   return {
///     digest,
///     size,
///     objectId,
///     partHash
///   };
/// }
func DecodeVersionHash(versionHash: String) -> (
  digest: String, size: UInt64, objectId: String, partHash: String
) {
  var digest = ""
  var size: UInt64 = 0
  var objectId = ""
  var partHash = ""

  if !versionHash.hasPrefix("hq__"), !versionHash.hasPrefix("tq__") {
    return ("", 0, "", "")
  }

  var hash = versionHash.replaceFirst(
    of: "hq__",
    with: "")

  debugPrint("HASH ", hash)

  if var bytes = Base58.base58Decode(hash) {
    let digestBytes = bytes[0...31]

    debugPrint("Digest Bytes ", digestBytes)

    digest = digestBytes.map { String(format: "%02hhx", $0) }.joined()
    debugPrint("Digest", digest)

    bytes = Array(bytes[32...])
    debugPrint("Bytes", bytes)

    // Determine size of varint content size
    var sizeLength = 0
    while bytes[sizeLength] >= 128 {
      sizeLength += 1
    }
    sizeLength += 1

    debugPrint("sizeLength", sizeLength)

    // Remove size
    let sizeBytes = bytes[0...sizeLength - 1]

    debugPrint("sizeBytes", sizeBytes)

    size = uVarInt(Array(sizeBytes)).value
    debugPrint("size", size)

    bytes = Array(bytes[sizeLength...])

    // Remaining bytes is object ID
    objectId = "iq__" + Base58.base58Encode(bytes)

    // Part hash is B58 encoded version hash without the ID
    partHash = "hqp_" + Base58.base58Encode(Array(digestBytes) + Array(sizeBytes))
  }

  // TODO:
  return (digest, size, objectId, partHash)
}

extension Array {
  func dividedIntoGroups(of i: Int = 3) -> [[Element]] {
    var copy = self
    var res = [[Element]]()
    while copy.count > i {
      res.append((0..<i).map { _ in copy.remove(at: 0) })
    }
    res.append(copy)
    return res
  }
}

/*
 func MakePlayerItemFromMediaOptions(fabric: Fabric,
                                     optionsJson: JSON?,
                                     offering: String = "default",
                                     title: String = "",
                                     description: String = "",
                                     imageThumb: String = ""
     ) async throws -> AVPlayerItem {

     debugPrint("MakePlayerItemFromOptionsJson ", optionsJson)

     var hlsPlaylistUrl: String = ""
     var playerItem : AVPlayerItem? = nil

     guard let options = optionsJson else {
         throw RuntimeError("MakePlayerItemFromOptionsJson options is nil")
     }

     if options["hls-clear"].exists() {
         hlsPlaylistUrl = try fabric.getHlsPlaylistFromMediaOptions(optionsJson: optionsJson, drm:"hls-clear", offering: offering)
         //print("Playlist URL \(hlsPlaylistUrl)")
         let urlAsset = AVURLAsset(url: URL(string: hlsPlaylistUrl)!)

         playerItem = AVPlayerItem(asset: urlAsset)
     }else if options["hls-sample-aes"].exists() {
         hlsPlaylistUrl = try fabric.getHlsPlaylistFromMediaOptions(optionsJson: optionsJson, drm:"hls-sample-aes", offering: offering)
         print("Playlist URL \(hlsPlaylistUrl)")
         let urlAsset = AVURLAsset(url: URL(string: hlsPlaylistUrl)!)

         playerItem = AVPlayerItem(asset: urlAsset)
     }else if options["hls-fairplay"].exists() {
         let licenseServer = options["hls-fairplay"]["properties"]["license_servers"][0].stringValue

         if(licenseServer.isEmpty)
         {
             throw RuntimeError("Error getting licenseServer")
         }
         print("license_server \(licenseServer)")

         hlsPlaylistUrl = try fabric.getHlsPlaylistFromMediaOptions(optionsJson: optionsJson,  drm:"hls-fairplay", offering: offering)
         //print("Playlist URL \(hlsPlaylistUrl)")

         let urlAsset = AVURLAsset(url: URL(string: hlsPlaylistUrl)!)

         ContentKeyManager.shared.contentKeySession.addContentKeyRecipient(urlAsset)
         ContentKeyManager.shared.contentKeyDelegate.setDRM(licenseServer:licenseServer, authToken: fabric.fabricToken)
         playerItem = AVPlayerItem(asset: urlAsset)

     }else{
         throw RuntimeError("No available playback options \(options)")
     }

     if let player = playerItem {
         await MainActor.run {
             player.externalMetadata.append(AVMeta(title, key:.commonKeyTitle))
             player.externalMetadata.append(AVMeta(description, key:.commonKeyDescription))
         }

         /*
         if let url = URL(string: imageThumb),
            let data = try? Data(contentsOf: url) {
             let image = AVMetaArtwork(value: data as NSData)
             player.externalMetadata.append(image)
         }
          */

         return player
     }

     throw RuntimeError("Error creating playerItem")
 }

  */

func MakePlayerItemFromVersionHash(
  fabric: Fabric,
  versionHash: String,
  params _: [JSON]? = [],
  offering: String = "default",
  title _: String = "",
  description _: String = "",
  imageThumb _: String = ""
) async throws -> AVPlayerItem {
  debugPrint("MakePlayerItemFromVersionHash ", versionHash)
  let options = try await fabric.getOptions(versionHash: versionHash, offering: offering)
  debugPrint("getOptions ", options)
  return try await MakePlayerItemFromOptionsJson(
    fabric: fabric, optionsJson: options, versionHash: versionHash, offering: offering)
}

func MakePlayerItemFromLink(
  fabric: Fabric,
  link: JSON?,
  params: [JSON]? = [],
  offering: String = "default",
  // hash: String = "",
  title _: String = "",
  description _: String = "",
  imageThumb _: String = ""
) async throws -> AVPlayerItem {
  debugPrint("MakePlayerItemFromLink ", link)
  let options = try await fabric.getOptionsFromLink(link: link, params: params, offering: offering)
  debugPrint("getOptionsFromLink ", options)
  return try await MakePlayerItemFromOptionsJson(
    fabric: fabric, optionsJson: options.optionsJson, versionHash: options.versionHash,
    offering: offering)
}

func MakePlayerItemFromOptionsJson(
  fabric: Fabric,
  optionsJson: JSON?,
  versionHash: String,
  offering: String = "default",
  title: String = "",
  description: String = "",
  imageThumb: String = ""
) async throws -> AVPlayerItem {
  // debugPrint("MakePlayerItemFromOptionsJson ", optionsJson)

  var hlsPlaylistUrl = ""
  var playerItem: AVPlayerItem? = nil

  guard let options = optionsJson else {
    throw RuntimeError("MakePlayerItemFromOptionsJson options is nil")
  }

  if options["hls-clear"].exists() {
    hlsPlaylistUrl = try fabric.getHlsPlaylistFromOptions(
      optionsJson: optionsJson, hash: versionHash, drm: "hls-clear", offering: offering)
    // print("Playlist URL \(hlsPlaylistUrl)")
    let urlAsset = AVURLAsset(url: URL(string: hlsPlaylistUrl)!)

    playerItem = AVPlayerItem(asset: urlAsset)
  } else if options["hls-aes128"].exists() {
    hlsPlaylistUrl = try fabric.getHlsPlaylistFromOptions(
      optionsJson: optionsJson, hash: versionHash, drm: "hls-aes128", offering: offering)
    print("Playlist URL \(hlsPlaylistUrl)")
    let urlAsset = AVURLAsset(url: URL(string: hlsPlaylistUrl)!)

    playerItem = AVPlayerItem(asset: urlAsset)
  } else if options["hls-fairplay"].exists() {
    let licenseServer = options["hls-fairplay"]["properties"]["license_servers"][0].stringValue

    if licenseServer.isEmpty {
      throw RuntimeError("Error getting licenseServer")
    }
    print("license_server \(licenseServer)")

    hlsPlaylistUrl = try fabric.getHlsPlaylistFromOptions(
      optionsJson: optionsJson, hash: versionHash, drm: "hls-fairplay", offering: offering)
    // print("Playlist URL \(hlsPlaylistUrl)")

    let urlAsset = AVURLAsset(url: URL(string: hlsPlaylistUrl)!)

    ContentKeyManager.shared.contentKeySession.addContentKeyRecipient(urlAsset)
    ContentKeyManager.shared.contentKeyDelegate.setDRM(
      licenseServer: licenseServer, authToken: fabric.fabricToken)
    playerItem = AVPlayerItem(asset: urlAsset)

  } else if options["hls-sample-aes"].exists() {
    hlsPlaylistUrl = try fabric.getHlsPlaylistFromOptions(
      optionsJson: optionsJson, hash: versionHash, drm: "hls-sample-aes", offering: offering)
    print("Playlist URL \(hlsPlaylistUrl)")
    let urlAsset = AVURLAsset(url: URL(string: hlsPlaylistUrl)!)

    playerItem = AVPlayerItem(asset: urlAsset)
  } else {
    throw RuntimeError("No available playback options \(options)")
  }

  if let player = playerItem {
    await MainActor.run {
      player.externalMetadata.append(AVMeta(title, key: .commonKeyTitle))
      player.externalMetadata.append(AVMeta(description, key: .commonKeyDescription))
    }

    do {
      if let url = URL(string: imageThumb) {
        let (data, _) = try await URLSession.shared.data(from: url)
        let image = AVMetaArtwork(value: data as NSData)
        player.externalMetadata.append(image)
      }
    } catch {
      print("Error getting player info thumbnail ", error)
    }

    return player
  }

  throw RuntimeError("Error creating playerItem")
}

func MakePlayerItemFromMediaOptionsJson(
  fabric: Fabric,
  optionsJson: JSON?,
  offering: String = "default",
  title: String = "",
  description: String = "",
  imageThumb: String = ""
) async throws -> AVPlayerItem {
  debugPrint("MakePlayerItemFromOptionsJson ", optionsJson)

  var hlsPlaylistUrl = ""
  var playerItem: AVPlayerItem? = nil

  guard let options = optionsJson else {
    throw RuntimeError("MakePlayerItemFromOptionsJson options is nil")
  }

  if options["hls-clear"].exists() {
    hlsPlaylistUrl = try fabric.getHlsPlaylistFromMediaOptions(
      optionsJson: optionsJson, drm: "hls-clear", offering: offering)
    print("Playlist URL \(hlsPlaylistUrl)")
    let urlAsset = AVURLAsset(url: URL(string: hlsPlaylistUrl)!)

    playerItem = AVPlayerItem(asset: urlAsset)
  } else if options["hls-aes128"].exists() {
    hlsPlaylistUrl = try fabric.getHlsPlaylistFromMediaOptions(
      optionsJson: optionsJson, drm: "hls-aes128", offering: offering)
    print("Playlist URL \(hlsPlaylistUrl)")
    let urlAsset = AVURLAsset(url: URL(string: hlsPlaylistUrl)!)

    playerItem = AVPlayerItem(asset: urlAsset)
  } else if options["hls-fairplay"].exists() {
    let licenseServer = options["hls-fairplay"]["properties"]["license_servers"][0].stringValue

    if licenseServer.isEmpty {
      throw RuntimeError("Error getting licenseServer")
    }
    print("license_server \(licenseServer)")

    hlsPlaylistUrl = try fabric.getHlsPlaylistFromMediaOptions(
      optionsJson: optionsJson, drm: "hls-fairplay", offering: offering)
    print("Playlist URL \(hlsPlaylistUrl)")

    let urlAsset = AVURLAsset(url: URL(string: hlsPlaylistUrl)!)

    ContentKeyManager.shared.contentKeySession.addContentKeyRecipient(urlAsset)
    ContentKeyManager.shared.contentKeyDelegate.setDRM(
      licenseServer: licenseServer, authToken: fabric.fabricToken)
    playerItem = AVPlayerItem(asset: urlAsset)

  } else if options["hls-sample-aes"].exists() {
    hlsPlaylistUrl = try fabric.getHlsPlaylistFromMediaOptions(
      optionsJson: optionsJson, drm: "hls-sample-aes", offering: offering)
    print("Playlist URL \(hlsPlaylistUrl)")
    let urlAsset = AVURLAsset(url: URL(string: hlsPlaylistUrl)!)

    playerItem = AVPlayerItem(asset: urlAsset)
  } else {
    throw RuntimeError("No available playback options \(options)")
  }

  if let player = playerItem {
    await MainActor.run {
      player.externalMetadata.append(AVMeta(title, key: .commonKeyTitle))
      player.externalMetadata.append(AVMeta(description, key: .commonKeyDescription))
    }

    do {
      if let url = URL(string: imageThumb) {
        let (data, _) = try await URLSession.shared.data(from: url)
        let image = AVMetaArtwork(value: data as NSData)
        player.externalMetadata.append(image)
      }
    } catch {
      print("Error getting player info thumbnail ", error)
    }
    return player
  }

  throw RuntimeError("Error creating playerItem")
}

func AVMeta(_ data: String, key: AVMetadataKey) -> AVMutableMetadataItem {
  let mdi = AVMutableMetadataItem()
  mdi.locale = NSLocale.current
  mdi.key = key as (NSCopying & NSObjectProtocol)
  mdi.keySpace = AVMetadataKeySpace.common
  mdi.value = data as (NSCopying & NSObjectProtocol)?
  return mdi
}

func AVMetaArtwork(value: Any) -> AVMetadataItem {
  let item = AVMutableMetadataItem()
  item.identifier = AVMetadataIdentifier(
    rawValue: AVMetadataIdentifier.commonIdentifierArtwork.rawValue)
  item.value = value as? NSCopying & NSObjectProtocol
  item.extendedLanguageTag = "und"
  return item.copy() as! AVMetadataItem
}

func parseDateString(_ dateString: String) -> Date? {
  let dateFormatter = ISO8601DateFormatter()
  dateFormatter.formatOptions = [
    .withFractionalSeconds,
    .withFullDate,
    .withTime,  // without time zone
    .withColonSeparatorInTime,
    .withDashSeparatorInDate,
  ]
  var date = dateFormatter.date(from: dateString)

  if date == nil {
    dateFormatter.formatOptions = [
      .withFullDate,
      .withTime,
      .withColonSeparatorInTime,
      .withDashSeparatorInDate,
    ]
    date = dateFormatter.date(from: dateString)
  }
  return date
}
