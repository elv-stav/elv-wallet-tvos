import Alamofire
import Foundation

class NetworkManager {
  let configStore: FabricConfigStore
  let accountStore: AccountStore

  private var session: Session

  init(configStore: FabricConfigStore, accountStore: AccountStore) {
    self.configStore = configStore
    self.accountStore = accountStore
    let interceptor = AuthInterceptor(accountStore: accountStore)
    self.session = Session(interceptor: interceptor)
  }

  func request<T: Codable>(_ path: String) async -> T {
    let baseUrl = configStore.config.getAuthServices()[0].ensuringSuffix("/")
    let response = await session.request(baseUrl + path)
      .validate()
      .serializingDecodable(T.self)
      .response
    return response.value!
  }
}

class AuthInterceptor: RequestInterceptor {
  private var accountStore: AccountStore
  private var isRefreshing = false
  private let lock = NSLock()

  init(accountStore: AccountStore) {
    self.accountStore = accountStore
  }

  // Add auth header to requests
  func adapt(
    _ urlRequest: URLRequest, for session: Session,
    completion: @escaping (Result<URLRequest, Error>) -> Void
  ) {
    var request = urlRequest
    let path = urlRequest.url?.relativePath ?? ""
    if path.contains("wlt/login/jwt") {
      // Only used in deeplink auth flow.
      //XXX: skip until we figure out where this is saved after the big refactor
      request.setValue("Bearer \("idToken-placeholder")", forHTTPHeaderField: "Authorization")
    } else if path.contains("wlt/sign/csat"),
      let clusterToken = accountStore.accountManager.currentAccount?.clusterToken
    {
      request.setValue("Bearer \(clusterToken)", forHTTPHeaderField: "Authorization")
    } else {
      let token =
        accountStore.accountManager.currentAccount?.fabricToken ?? accountStore.staticToken
      request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    }
    completion(.success(request))
  }

  // Retry on 401/403 after refreshing token
  func retry(
    _ request: Request, for session: Session, dueTo error: Error,
    completion: @escaping (RetryResult) -> Void
  ) {
    guard let response = request.task?.response as? HTTPURLResponse,
      [401, 403].contains(response.statusCode)
    else {
      completion(.doNotRetry)
      return
    }

    lock.lock()
    guard !isRefreshing else {
      lock.unlock()
      completion(.retryWithDelay(0.5))  // Wait for ongoing refresh
      return
    }
    isRefreshing = true
    lock.unlock()

    Task {
      do {
        let newToken = try await refreshToken()
        lock.lock()
        // XXX: TODO
        //        accessToken = newToken
        isRefreshing = false
        lock.unlock()
        completion(.retry)
      } catch {
        lock.lock()
        isRefreshing = false
        lock.unlock()
        completion(.doNotRetryWithError(error))
      }
    }
  }

  // Returns new fabricToken
  private func refreshToken() async -> String {
    // TODO...
    return "TODO"
  }
}
