//
//  AsyncSequence+Just.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


/// Simple one-element `AsyncStream` that immediately completes.
func justAsync<E>(_ element: E) -> AsyncStream<E> {
    return AsyncStream<E> { continuation in
        continuation.yield(element)
        continuation.finish()
    }
}

/// Simple one-action `AsyncStream` that immediately completes.
func justAction(_ action: AppAction) -> AsyncStream<AppAction> {
    return justAsync(action)
}
