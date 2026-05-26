// MARK: - AlamofireNetworkClient

// This is a Capability Implementation module — it wraps the Alamofire SDK behind
// the `NetworkClient` protocol defined in the Interface. This is the only place
// in the entire codebase where `import Alamofire` appears. Features never import
// Alamofire directly; they depend on `NetworkCapabilityInterface` instead.
//
// The `@_exported import` re-exports the Interface so that consumers importing
// `NetworkCapability` automatically get the protocol and domain types.

import Alamofire
import Foundation
@_exported import NetworkCapabilityInterface

/// Concrete `NetworkClient` implementation backed by Alamofire.
///
/// The App layer creates an instance of this and injects it into feature factories.
/// Features only see the `NetworkClient` protocol — they don't know Alamofire exists.
public struct AlamofireNetworkClient: NetworkClient {
    public init() {}

    public func perform(_ request: NetworkRequest) async throws -> NetworkResponse {
        let afMethod = Alamofire.HTTPMethod(rawValue: request.method.rawValue)

        let headers = HTTPHeaders(request.headers.map { HTTPHeader(name: $0.key, value: $0.value) })

        let dataRequest: DataRequest
        if let body = request.body {
            var urlRequest = try URLRequest(url: request.url, method: afMethod, headers: headers)
            urlRequest.httpBody = body
            dataRequest = AF.request(urlRequest)
        } else {
            dataRequest = AF.request(
                request.url,
                method: afMethod,
                headers: headers,
            )
        }

        let response = await dataRequest.serializingData().response

        guard let httpResponse = response.response else {
            if let error = response.error {
                throw NetworkError.unknown(error)
            }
            throw NetworkError.noData
        }

        switch response.result {
        case let .success(data):
            let responseHeaders: [String: String] = Dictionary(
                uniqueKeysWithValues: httpResponse.allHeaderFields.compactMap { key, value -> (String, String)? in
                    guard let keyString = key as? String, let valueString = value as? String else {
                        return nil
                    }
                    return (keyString, valueString)
                },
            )

            return NetworkResponse(
                data: data,
                statusCode: httpResponse.statusCode,
                headers: responseHeaders,
            )

        case let .failure(error):
            throw NetworkError.requestFailed(
                statusCode: httpResponse.statusCode,
                data: response.data,
            )
        }
    }
}
