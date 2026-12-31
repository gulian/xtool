import DeveloperAPI
import Foundation
import Testing
@testable import XKit

@Test func wifiEntitlementsAskForTheirCapabilities() throws {
    let plist = try PropertyListSerialization.data(
        fromPropertyList: [
            HotspotConfigurationEntitlement.identifier: true,
            AccessWiFiInformationEntitlement.identifier: true,
        ],
        format: .xml,
        options: 0
    )
    let entitlements = try PropertyListDecoder().decode(Entitlements.self, from: plist)
    let capabilities = try Set(entitlements.entitlements().compactMap(\.anyCapability?.capabilityType))

    #expect(capabilities == [.init(.hotSpot), .init(.accessWifiInformation)])
}
