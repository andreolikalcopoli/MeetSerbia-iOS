//
//  String.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 19.6.25..
//

import Foundation
import UIKit

extension String {
    func codeImagePath() -> String {
        return self.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? self
    }
    
    func toImageURL() -> URL? {
        let trimmed = self.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // If already full URL → return as-is
        if trimmed.hasPrefix("http://") || trimmed.hasPrefix("https://") {
            return URL(string: trimmed)
        }
        
        // Normalize path (ensure "images/")
        let path = trimmed.hasPrefix("images/") ? trimmed : "images/\(trimmed)"
        
        // Encode
        let encoded = path.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? path
                
        return URL(string: Constants.BASE_URL + "/" + encoded)
    }
    
    var htmlToAttributedStringWithIncreasedFontSize: NSAttributedString? {
        // Replace the specific URL with the new URL
        let modifiedHtmlString = self.replacingOccurrences(of: "https://mts.rs/Privatni/Korisnicka-zona/Kontakt/Kako-do-nas", with: "https://mts.rs")
        
        guard let data = modifiedHtmlString.data(using: .utf8) else { return nil }
        do {
            let attributedString = try NSMutableAttributedString(data: data,
                                                                 options: [.documentType: NSAttributedString.DocumentType.html, .characterEncoding: String.Encoding.utf8.rawValue],
                                                                 documentAttributes: nil)
            
            // Increase font size by 4 points
            attributedString.enumerateAttribute(.font, in: NSRange(location: 0, length: attributedString.length), options: []) { value, range, _ in
                if let font = value as? UIFont {
                    let newFont = font.withSize(font.pointSize + 4)
                    attributedString.addAttribute(.font, value: newFont, range: range)
                }
            }
            
            return attributedString
        } catch {
            print("Error creating attributed string from HTML: \(error)")
            return nil
        }
    }
    
    var htmlToString: String {
        return htmlToAttributedStringWithIncreasedFontSize?.string ?? ""
    }
    
    func codeImagePath() -> String? {
        // First, percent-encode the path
        let encodedString = self.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed)
        
        // Then, explicitly encode the slashes as "%2F"
        let finalEncodedString = encodedString?.replacingOccurrences(of: "/", with: "%2F")
        
        return finalEncodedString
    }
    
    func idFromJWT() -> String? {
        let segments = self.split(separator: ".")
        guard segments.count >= 2 else { return nil } // JWT should have at least 2 parts
        
        let payloadSegment = String(segments[1])
        
        // Decode Base64URL (JWT uses URL-safe Base64)
        var base64 = payloadSegment.replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        
        // Pad base64 if needed
        while base64.count % 4 != 0 {
            base64.append("=")
        }
        
        guard let payloadData = Data(base64Encoded: base64) else {
            print("Error: Invalid base64 encoding in JWT payload")
            return nil
        }
        
        // Convert Data to Dictionary
        guard let json = try? JSONSerialization.jsonObject(with: payloadData, options: []),
              let payloadDict = json as? [String: Any],
              let id = payloadDict["Id"] as? String else {
            print("Error: Could not extract 'Id' from JWT payload")
            return nil
        }
        
        return id
    }
    
    var htmlToAttributedStringSwiftUI: AttributedString {
        guard let data = data(using: .utf8) else {
            return AttributedString(self)
        }

        do {
            let nsAttr = try NSMutableAttributedString(
                data: data,
                options: [
                    .documentType: NSAttributedString.DocumentType.html,
                    .characterEncoding: String.Encoding.utf8.rawValue
                ],
                documentAttributes: nil
            )

            let fullRange = NSRange(location: 0, length: nsAttr.length)
            nsAttr.removeAttribute(.foregroundColor, range: fullRange)
            nsAttr.removeAttribute(.font, range: fullRange)

            return AttributedString(nsAttr)
        } catch {
            return AttributedString(self)
        }
    }

    func normalizedCategoryName() -> String {
        let cleaned = self
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            .replacingOccurrences(of: "-", with: " ")
            .replacingOccurrences(of: "_", with: " ")
        
        return cleaned
            .components(separatedBy: .whitespaces)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}
