import Foundation
import Observation

//XXX: in Android we call this EnvironmentStore, but here the name Environment is reseved for the distinction between prod/staging, and not main/demov3
@Observable
class NetworkStore {
  private var _selectedNetwork: String {
    didSet {
      debugPrint("Network changed: \(_selectedNetwork)")
      UserDefaults.standard.set(_selectedNetwork, forKey: "selected_network")
    }
  }

  var selectedNetwork: AppMode {
    get { AppMode.init(rawValue: _selectedNetwork) ?? .main }
    set(new) { _selectedNetwork = new.rawValue }
  }

  init() {
    _selectedNetwork =
      UserDefaults.standard.string(forKey: "selected_network") ?? AppMode.main.rawValue
  }
}
