@testable import DesignSystem
import Testing

@Test("DesignSystem version is set")
func designSystemVersion() {
    #expect(DesignSystem.version == "1.0")
}
