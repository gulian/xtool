import Foundation
import Testing
@testable import XKit

@Test func communicationNotificationsEntitlementAsksForNoCapability() throws {
    let plist = try PropertyListSerialization.data(
        fromPropertyList: [CommunicationNotificationsEntitlement.identifier: true],
        format: .xml,
        options: 0
    )
    let entitlements = try PropertyListDecoder().decode(Entitlements.self, from: plist)
    let communication = try #require(
        entitlements.entitlements().compactMap { $0 as? CommunicationNotificationsEntitlement }.first
    )

    #expect(communication.rawValue)
    #expect(communication.anyCapability == nil)
}
