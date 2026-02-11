import Foundation
import Observation

//XXX: in Android we call this EnvironmentStore, but here the name Environment is reseved for the distinction between prod/staging, and not main/demov3
@Observable
class NetworkStore {
  static let shared = NetworkStore()

  var selectedNetwork: AppMode {
    didSet {
      debugPrint("Network changed: \(selectedNetwork)")
      UserDefaults.standard.set(selectedNetwork.rawValue, forKey: "selected_network")
    }
  }

  var environment: APIEnvironment {
    didSet {
      debugPrint("Environemnt changed: \(environment)")
      UserDefaults.standard.set(environment.rawValue, forKey: "api_environment")
    }
  }

  private init() {
    let envVal = UserDefaults.standard.string(forKey: "api_environment") ?? ""
    environment = APIEnvironment.init(rawValue: envVal) ?? APIEnvironment.prod

    let networkVal = UserDefaults.standard.string(forKey: "selected_network") ?? ""
    selectedNetwork = AppMode.init(rawValue: networkVal) ?? AppMode.main
  }
}
