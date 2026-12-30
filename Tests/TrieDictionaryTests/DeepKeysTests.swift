import XCTest
@testable import TrieDictionary

/// Each key that is the start of another puts its entry one level further
/// down, so keys can make a trie of any depth.
final class DeepKeysTests: XCTestCase {
    func testKeysNestedThousandsDeepAreSetReadMergedAndRemovedOnASmallStack() {
        let levels = 2000
        let finished = expectation(description: "finished")
        let small = Thread {
            let key = { String(repeating: "k", count: $0) }
            var trie = TrieDictionary<Int>()
            for level in 1...levels { trie[key(level)] = level }
            XCTAssertEqual(trie.count, levels)
            XCTAssertEqual(trie[key(levels)], levels)
            XCTAssertEqual(trie.keys().count, levels)
            XCTAssertEqual(trie.values().count, levels)
            XCTAssertEqual(trie.getValuesAlongPath(key(levels)).count, levels)
            XCTAssertEqual(trie.traverse(key(levels - 1)).count, 2)
            XCTAssertTrue(trie.isFullyCompressed)
            XCTAssertEqual(trie.merge(other: trie) { mine, theirs in mine + theirs }[key(levels)], 2 * levels)
            trie[key(levels)] = nil
            XCTAssertEqual(trie.count, levels - 1)
            trie = TrieDictionary()
            finished.fulfill()
        }
        small.stackSize = 512 << 10
        small.start()
        wait(for: [finished], timeout: 120)
    }
}
