func createDIGraph() {

}

struct DI {
  static func create() -> DI {
    let networkStore = NetworkStore()
    let fabricConfigStore = FabricConfigStore(networkStore: networkStore)

    return DI(networkStore: networkStore, fabricConfigStore: fabricConfigStore)
  }

  let networkStore: NetworkStore
  let fabricConfigStore: FabricConfigStore
}
