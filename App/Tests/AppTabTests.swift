@testable import KLoveClone
import Testing

struct AppTabTests {
    @Test("Given AppTab.music, then icon is music.note.list and title is Music")
    func musicTab() {
        #expect(AppTab.music.icon == "music.note.list")
        #expect(AppTab.music.title == "Music")
    }

    @Test("Given AppTab.faith, then icon is book and title is Faith")
    func faithTab() {
        #expect(AppTab.faith.icon == "book")
        #expect(AppTab.faith.title == "Faith")
    }

    @Test("Given AppTab.more, then icon is line.3.horizontal and title is More")
    func moreTab() {
        #expect(AppTab.more.icon == "line.3.horizontal")
        #expect(AppTab.more.title == "More")
    }

    @Test("Given AppTab.allCases, then count is 3")
    func allCasesCount() {
        #expect(AppTab.allCases.count == 3)
    }
}
