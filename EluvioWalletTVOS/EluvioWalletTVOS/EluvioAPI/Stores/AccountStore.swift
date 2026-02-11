import Foundation
import Observation

@Observable
class AccountStore {
  static var shared = AccountStore()

  var staticToken: String

  //temp
  let accountManager = AccountManager()

  var account: Account? {
    accountManager.currentAccount
  }

  private init() {
    let configStore = FabricConfigStore.shared
    self.staticToken = createStaticToken(configStore.config)
    withObservationTracking {
      self.staticToken = createStaticToken(configStore.config)
    }
  }
}

private func createStaticToken(_ config: FabricConfiguration) -> String {
  do {
    let qspaceId = config.qspace.id
    let dict: [String: Any] = ["qspace_id": qspaceId]
    let jsonData = try JSONSerialization.data(withJSONObject: dict, options: [])
    let jsonString = String(data: jsonData, encoding: String.Encoding.utf8)!
    return jsonString.base64()
  } catch {
    print(error.localizedDescription)
  }

  return ""
}
