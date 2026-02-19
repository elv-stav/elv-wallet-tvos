import Foundation

/// Recursively resolves permissions and updates entities with resolved permissions.
enum PermissionResolver {

    static func resolvePermissions(
        _ permissionable: any Permissionable,
        parentPermissions: ResolvedPermission? = nil,
        permissionStates: PermissionStateMap
    ) {
        resolveContentPermissions(permissionable, parentPermissions: parentPermissions, permissionStates: permissionStates)

        for child in permissionable.permissionChildren {
            resolvePermissions(child, parentPermissions: permissionable.resolvedPermissions, permissionStates: permissionStates)
        }
    }

    static func resolvePermissions(
        _ permissionables: [any Permissionable],
        parentPermissions: ResolvedPermission? = nil,
        permissionStates: PermissionStateMap
    ) {
        for permissionable in permissionables {
            resolvePermissions(permissionable, parentPermissions: parentPermissions, permissionStates: permissionStates)
        }
    }

    // MARK: - Private

    private static func resolveContentPermissions(
        _ permissionable: any Permissionable,
        parentPermissions: ResolvedPermission?,
        permissionStates: PermissionStateMap
    ) {
        guard let rawPermissions = permissionable.permissions else {
            // No permissions defined, inherit parent as-is
            permissionable.resolvedPermissions = parentPermissions
            return
        }

        if let parentPermissions {
            permissionable.resolvedPermissions = merge(
                parent: parentPermissions,
                child: rawPermissions,
                permissionStates: permissionStates
            )
        } else {
            // Top level, resolve with own permissions as parent
            permissionable.resolvedPermissions = merge(
                parent: rawPermissions.toResolvedPermission(permissionStates: permissionStates),
                child: nil,
                permissionStates: permissionStates
            )
        }
    }

    /// Merges parent and child permissions. Parent permissions take over once we hit an unauthorized state.
    private static func merge(
        parent: ResolvedPermission,
        child: PermissionsDto?,
        permissionStates: PermissionStateMap
    ) -> ResolvedPermission {
        guard let child else {
            // No child permissions, inherit parent
            return parent
        }

        if !parent.authorized {
            // Parent is not authorized — everything down the line is unauthorized.
            // Use parent's fields, fill gaps from child.
            return ResolvedPermission(
                authorized: false,
                behavior: parent.behavior,
                secondaryPurchaseOption: parent.secondaryPurchaseOption.isEmpty
                    ? (child.secondary_market_purchase_option ?? "") : parent.secondaryPurchaseOption,
                alternatePageId: parent.alternatePageId.isEmpty
                    ? (child.alternate_page_id ?? "") : parent.alternatePageId,
                permissionItemIds: parent.permissionItemIds.isEmpty
                    ? (child.permission_item_ids ?? []) : parent.permissionItemIds
            )
        } else {
            // Parent is authorized — child checks its own permissions.
            let childResolved = child.toResolvedPermission(permissionStates: permissionStates)
            return ResolvedPermission(
                authorized: childResolved.authorized,
                behavior: child.behavior ?? parent.behavior,
                secondaryPurchaseOption: child.secondary_market_purchase_option ?? parent.secondaryPurchaseOption,
                alternatePageId: child.alternate_page_id ?? parent.alternatePageId,
                permissionItemIds: (child.permission_item_ids ?? []).isEmpty
                    ? parent.permissionItemIds : (child.permission_item_ids ?? [])
            )
        }
    }
}

// MARK: - PermissionsDto helpers

extension PermissionsDto {
    func toResolvedPermission(permissionStates: PermissionStateMap) -> ResolvedPermission {
        ResolvedPermission(
            authorized: calcAuthorized(permissionStates: permissionStates),
            behavior: behavior ?? .hide,
            secondaryPurchaseOption: secondary_market_purchase_option ?? "",
            alternatePageId: alternate_page_id ?? "",
            permissionItemIds: permission_item_ids ?? []
        )
    }

    func calcAuthorized(permissionStates: PermissionStateMap) -> Bool {
        let ids = permission_item_ids ?? []
        return ids.isEmpty || ids.contains { permissionStates[$0]?.authorized == true }
    }
}
