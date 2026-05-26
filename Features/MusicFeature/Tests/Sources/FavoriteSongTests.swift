import Foundation
import MusicFeatureInterface
import Testing

struct FavoriteSongTests {
    @Test("Given FavoriteSong with all fields, then properties match provided values")
    func allFieldsMatch() {
        let date = Date.now
        let song = FavoriteSong(songTitle: "Stand In Your Love", artistName: "Josh Baldwin", albumArtURL: "https://example.com/art.jpg", favoritedAt: date)
        #expect(song.songTitle == "Stand In Your Love")
        #expect(song.artistName == "Josh Baldwin")
        #expect(song.albumArtURL == "https://example.com/art.jpg")
        #expect(song.favoritedAt == date)
    }

    @Test("Given two FavoriteSongs with same title and artist, then they are Equatable")
    func sameSongsAreEqual() {
        let date = Date.now
        let a = FavoriteSong(songTitle: "Joy", artistName: "for KING + COUNTRY", favoritedAt: date)
        let b = FavoriteSong(songTitle: "Joy", artistName: "for KING + COUNTRY", favoritedAt: date)
        #expect(a == b)
    }

    @Test("Given two FavoriteSongs with different titles, then they are not equal")
    func differentSongsAreNotEqual() {
        let a = FavoriteSong(songTitle: "Joy", artistName: "for KING + COUNTRY")
        let b = FavoriteSong(songTitle: "Forever", artistName: "for KING + COUNTRY")
        #expect(a != b)
    }

    @Test("Given FavoriteSong, then it round-trips through JSONEncoder/JSONDecoder")
    func codableRoundTrip() throws {
        let song = FavoriteSong(songTitle: "Testimony", artistName: "Terrian", albumArtURL: "https://example.com/art.jpg")
        let data = try JSONEncoder().encode(song)
        let decoded = try JSONDecoder().decode(FavoriteSong.self, from: data)
        #expect(decoded.songTitle == song.songTitle)
        #expect(decoded.artistName == song.artistName)
        #expect(decoded.albumArtURL == song.albumArtURL)
    }
}
