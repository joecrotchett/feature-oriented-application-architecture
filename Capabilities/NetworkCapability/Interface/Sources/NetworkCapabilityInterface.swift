// MARK: - NetworkCapabilityInterface

// This is a Capability Interface module — it defines SDK-agnostic protocols and types
// that Features depend on. It has zero internal dependencies, so any module can import
// it without pulling in 3rd-party SDKs like Alamofire.

import Foundation

/// Version marker for the NetworkCapability module.
public enum NetworkCapability {
    public static var version = "1.0"
}

// MARK: - Domain Types

/// An HTTP method for network requests.
public enum HTTPMethod: String, Sendable {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
}

/// A network request described without any SDK-specific types.
/// Features construct these and pass them to a `NetworkClient` — they never
/// need to know which HTTP library fulfills the request.
public struct NetworkRequest: Sendable {
    public let url: URL
    public let method: HTTPMethod
    public let headers: [String: String]
    public let body: Data?

    public init(
        url: URL,
        method: HTTPMethod = .get,
        headers: [String: String] = [:],
        body: Data? = nil,
    ) {
        self.url = url
        self.method = method
        self.headers = headers
        self.body = body
    }
}

/// A network response described without any SDK-specific types.
public struct NetworkResponse: Sendable {
    public let data: Data
    public let statusCode: Int
    public let headers: [String: String]

    public init(data: Data, statusCode: Int, headers: [String: String] = [:]) {
        self.data = data
        self.statusCode = statusCode
        self.headers = headers
    }
}

/// Errors that can occur during network operations.
public enum NetworkError: Error, Sendable {
    case invalidURL
    case requestFailed(statusCode: Int, data: Data?)
    case noData
    case decodingFailed(Error)
    case unknown(Error)
}

// MARK: - Protocol

/// The contract for performing network requests.
///
/// Features depend on this protocol, never on a concrete HTTP library.
/// The App layer wires in the real implementation (e.g., `AlamofireNetworkClient`),
/// while tests and previews can use a fake that returns canned responses.
public protocol NetworkClient: Sendable {
    /// Perform a network request and return the response.
    func perform(_ request: NetworkRequest) async throws -> NetworkResponse
}
