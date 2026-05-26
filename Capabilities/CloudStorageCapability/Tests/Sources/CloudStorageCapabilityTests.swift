import CloudStorageCapabilityInterface
import Testing

// MARK: - CloudStorageError Tests

struct CloudStorageErrorTests {
    @Test(
        "Given each CloudStorageError case, then it conforms to Error",
        arguments: [
            CloudStorageError.documentNotFound,
            CloudStorageError.permissionDenied,
            CloudStorageError.encodingFailed("test"),
            CloudStorageError.decodingFailed("test"),
            CloudStorageError.networkError("test"),
            CloudStorageError.quotaExceeded,
            CloudStorageError.unavailable,
            CloudStorageError.unknown("test"),
        ],
    )
    func errorConformance(error: CloudStorageError) {
        #expect(error is any Error)
    }

    @Test("Given unknown error with message, then associated value is preserved")
    func unknownErrorPreservesMessage() {
        if case let .unknown(value) = CloudStorageError.unknown("custom message") {
            #expect(value == "custom message")
        } else {
            Issue.record("Expected .unknown case")
        }
    }
}

// MARK: - Version Test

@Test("CloudStorageCapability version is 1.0")
func cloudStorageCapabilityVersion() {
    #expect(CloudStorageCapabilityVersion.version == "1.0")
}
