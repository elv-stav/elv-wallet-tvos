import Foundation

final class Router: ObservableObject {
  @Published var routes = [Routes]()

  func push(to route: Routes) {
    routes.append(route)
  }

  func replace(with route: Routes) {
    _ = routes.popLast()
    routes.append(route)
  }

  func reset() {
    routes = []
  }

  func navigateBack() {
    _ = routes.popLast()
  }
}
