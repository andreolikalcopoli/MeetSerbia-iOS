//
//  Data.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 21.5.25..
//
import Foundation

extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}

extension KeyedDecodingContainer {
    func decodeSafeArrayIfPresent<T: Decodable>(
        _ type: T.Type,
        forKey key: Key
    ) -> [T]? {
        guard var container = try? nestedUnkeyedContainer(forKey: key) else {
            return nil
        }

        var result: [T] = []

        while !container.isAtEnd {
            if let item = try? container.decode(T.self) {
                result.append(item)
            } else {
                _ = try? container.decode(DummyDecodable.self)
            }
        }

        return result
    }
}

private struct DummyDecodable: Decodable {}
