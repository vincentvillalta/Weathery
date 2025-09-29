//
//  NetworkRequest.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

struct NetworkRequest {
    let url: URL
    let method: HTTPMethod
    let headers: [String: String]
    let queryParameters: [String: String]
    let timeout: TimeInterval
    let retryCount: Int
    let throttleDelay: TimeInterval
    let body: Data?

    init(
        url: URL,
        method: HTTPMethod = .GET,
        headers: [String: String] = [:],
        queryParameters: [String: String] = [:],
        body: Data? = nil,
        timeout: TimeInterval = 10.0,
        retryCount: Int = 3,
        throttleDelay: TimeInterval = 0.5
    ) {
        self.url = url
        self.method = method
        self.headers = headers
        self.queryParameters = queryParameters
        self.body = body
        self.timeout = timeout
        self.retryCount = retryCount
        self.throttleDelay = throttleDelay
    }
}
