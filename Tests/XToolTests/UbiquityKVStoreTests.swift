import Foundation
import Testing
@testable import XKit

private func kvStore(
    requesting requested: String?,
    teamID: String = "TEAM123456",
    bundleID: String = "XTL-1.com.example.app"
) throws -> String? {
    var plist: [String: String] = [:]
    plist[UbiquityKVStoreEntitlement.identifier] = requested
    var entitlements = try PropertyListDecoder().decode(
        Entitlements.self,
        from: PropertyListEncoder().encode(plist)
    )
    try entitlements.update(teamID: .init(rawValue: teamID), bundleID: bundleID)
    return try entitlements.entitlements()
        .compactMap { $0 as? UbiquityKVStoreEntitlement }
        .first?
        .rawValue
}

@Test func kvStoreIsNeverAddedUnasked() throws {
    #expect(try kvStore(requesting: nil) == nil)
}

@Test func kvStoreXcodePlaceholderBecomesTheAppsStore() throws {
    #expect(
        try kvStore(requesting: "$(TeamIdentifierPrefix)$(CFBundleIdentifier)")
            == "TEAM123456.XTL-1.com.example.app"
    )
}

@Test func kvStoreKeepsATeamStore() throws {
    #expect(try kvStore(requesting: "TEAM123456.com.example.shared") == "TEAM123456.com.example.shared")
}

@Test func kvStoreDropsWhatTheTeamCannotName() throws {
    #expect(try kvStore(requesting: "OTHERTEAM1.com.example.app") == "TEAM123456.XTL-1.com.example.app")
    #expect(try kvStore(requesting: "TEAM123456.*") == "TEAM123456.XTL-1.com.example.app")
}

@Test func kvStoreAsksForTheICloudCapability() throws {
    let capability = UbiquityKVStoreEntitlement(rawValue: "TEAM123456.app").anyCapability
    #expect(capability?.capabilityType == .init(.icloud))
    #expect(capability?.isFree == false)
    #expect(capability?.settings?.first?.key == .init(.icloudVersion))
}
