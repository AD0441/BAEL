#!/usr/bin/env swift
import Foundation
import Vision
import Darwin

// Development-only check of fresh synthetic screenshots; never shipped in Bael.
// It detects missing visible controls, not click behavior or full accessibility.
// API: https://developer.apple.com/documentation/vision/recognizing-text-in-images
struct CaptureCheck: Encodable {
    let capture: String
    let passed: Bool
    let missing: [String]
}
let requirements: [(String, [String])] = [
    ("context-review-es-light", ["proteger datos", "seudonimizado", "he revisado", "guardar resultado"]),
    ("context-review-en-minimum-dark", ["protect data", "pseudonymized", "i have reviewed", "save result"]),
    ("human-review-en-dark", ["restore data", "review reports", "i have reviewed", "save result"]),
    ("history-warning-en-minimum-dark", ["history could not be saved", "review reports", "i have reviewed", "save result"]),
    ("batch-human-review-es-minimum", ["restaurar informes", "revisa los informes", "confirmo que la carpeta", "restaurar lote"])
]
func normalized(_ text: String) -> String {
    text.folding(options:[.caseInsensitive,.diacriticInsensitive],locale:Locale(identifier:"en_US_POSIX"))
        .split(whereSeparator:{$0.isWhitespace}).joined(separator:" ")
}
guard CommandLine.arguments.count == 2 else {
    print("Usage: swift script/check_native_captures.swift <fresh synthetic capture directory>")
    exit(2)
}
let directory=URL(fileURLWithPath:CommandLine.arguments[1],isDirectory:true)
var checks: [CaptureCheck]=[]
for (name, expected) in requirements {
    do {
        let request=VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.recognitionLanguages=["es-ES","en-US"]
        request.usesLanguageCorrection=false
        try VNImageRequestHandler(url:directory.appendingPathComponent(name+".png"),options:[:]).perform([request])
        let text=normalized((request.results ?? []).compactMap{$0.topCandidates(1).first?.string}.joined(separator:" "))
        let missing=expected.filter{!text.contains(normalized($0))}
        checks.append(CaptureCheck(capture:name,passed:missing.isEmpty,missing:missing))
    } catch {
        checks.append(CaptureCheck(capture:name,passed:false,missing:["image or OCR unavailable"]))
    }
}
let encoder=JSONEncoder();encoder.outputFormatting=[.prettyPrinted,.sortedKeys]
print(String(decoding:try encoder.encode(checks),as:UTF8.self))
exit(checks.allSatisfy(\.passed) ? 0:1)
