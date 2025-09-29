//
//  NetworkClientProtocol.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

protocol NetworkClientProtocol {
    func execute<T: Decodable>(_ request: NetworkRequest, responseType: T.Type) async throws -> T
    func execute<RequestBody: Encodable, T: Decodable>(_ request: NetworkRequest, body: RequestBody, responseType: T.Type) async throws -> T
}
