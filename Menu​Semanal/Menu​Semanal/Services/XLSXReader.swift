import Foundation
import Compression

struct XLSXReader {

    static func readRows(from url: URL) throws -> [[String]] {
        let data = try Data(contentsOf: url)
        guard data.count > 22 else { throw XLSXError.invalidFile }

        let files = try extractZIPFiles(from: data)

        let sharedStrings: [String]
        if let ssData = files["xl/sharedStrings.xml"] {
            sharedStrings = SharedStringsParser().parse(ssData)
        } else {
            sharedStrings = []
        }

        guard let sheetData = files["xl/worksheets/sheet1.xml"] else {
            throw XLSXError.missingSheet
        }

        return SheetParser(sharedStrings: sharedStrings).parse(sheetData)
    }

    // MARK: - ZIP Extraction

    private static func extractZIPFiles(from data: Data) throws -> [String: Data] {
        guard let eocdOffset = findEOCD(in: data) else {
            throw XLSXError.invalidFile
        }

        guard eocdOffset + 20 <= data.count else { throw XLSXError.invalidFile }

        let cdOffset = Int(readUInt32(data, at: eocdOffset + 16))
        let cdEntries = Int(readUInt16(data, at: eocdOffset + 10))

        guard cdOffset >= 0, cdOffset < data.count else { throw XLSXError.invalidFile }

        var files: [String: Data] = [:]
        var offset = cdOffset

        for _ in 0..<min(cdEntries, 1000) {
            guard offset + 46 <= data.count else { break }
            guard data[offset] == 0x50, data[offset + 1] == 0x4b,
                  data[offset + 2] == 0x01, data[offset + 3] == 0x02 else { break }

            let method = readUInt16(data, at: offset + 10)
            let compSize = Int(readUInt32(data, at: offset + 20))
            let uncompSize = Int(readUInt32(data, at: offset + 24))
            let nameLen = Int(readUInt16(data, at: offset + 28))
            let extraLen = Int(readUInt16(data, at: offset + 30))
            let commentLen = Int(readUInt16(data, at: offset + 32))
            let localOffset = Int(readUInt32(data, at: offset + 42))

            let nameStart = offset + 46
            guard nameStart + nameLen <= data.count else { break }
            let name = String(data: data[nameStart..<nameStart + nameLen], encoding: .utf8) ?? ""

            let nextOffset = nameStart + nameLen + extraLen + commentLen
            guard nextOffset > offset else { break }

            if !name.hasSuffix("/") && compSize > 0 && compSize < data.count {
                if localOffset + 30 <= data.count {
                    let localNameLen = Int(readUInt16(data, at: localOffset + 26))
                    let localExtraLen = Int(readUInt16(data, at: localOffset + 28))
                    let dataStart = localOffset + 30 + localNameLen + localExtraLen

                    if dataStart >= 0 && dataStart + compSize <= data.count {
                        let fileData = Data(data[dataStart..<dataStart + compSize])

                        if method == 0 {
                            files[name] = fileData
                        } else if method == 8 {
                            if let decompressed = decompress(fileData, expectedSize: uncompSize) {
                                files[name] = decompressed
                            }
                        }
                    }
                }
            }

            offset = nextOffset
        }

        return files
    }

    private static func findEOCD(in data: Data) -> Int? {
        let minOffset = max(0, data.count - 65557)
        guard data.count >= 22 else { return nil }
        for i in stride(from: data.count - 22, through: minOffset, by: -1) {
            if data[i] == 0x50 && data[i + 1] == 0x4b
                && data[i + 2] == 0x05 && data[i + 3] == 0x06 {
                return i
            }
        }
        return nil
    }

    private static func readUInt16(_ data: Data, at offset: Int) -> UInt16 {
        guard offset + 2 <= data.count else { return 0 }
        return UInt16(data[offset]) | (UInt16(data[offset + 1]) << 8)
    }

    private static func readUInt32(_ data: Data, at offset: Int) -> UInt32 {
        guard offset + 4 <= data.count else { return 0 }
        return UInt32(data[offset])
            | (UInt32(data[offset + 1]) << 8)
            | (UInt32(data[offset + 2]) << 16)
            | (UInt32(data[offset + 3]) << 24)
    }

    private static func decompress(_ data: Data, expectedSize: Int) -> Data? {
        guard !data.isEmpty else { return nil }
        let maxBuffer = 10_000_000
        let bufferSize = min(max(expectedSize, data.count * 4), maxBuffer)
        guard bufferSize > 0 else { return nil }

        let destinationBuffer = UnsafeMutablePointer<UInt8>.allocate(capacity: bufferSize)
        defer { destinationBuffer.deallocate() }

        let decodedSize = data.withUnsafeBytes { sourcePtr -> Int in
            guard let base = sourcePtr.bindMemory(to: UInt8.self).baseAddress else { return 0 }
            return compression_decode_buffer(
                destinationBuffer, bufferSize,
                base, data.count,
                nil,
                COMPRESSION_ZLIB
            )
        }

        guard decodedSize > 0 else { return nil }
        return Data(bytes: destinationBuffer, count: decodedSize)
    }

    enum XLSXError: LocalizedError {
        case invalidFile
        case missingSheet

        var errorDescription: String? {
            switch self {
            case .invalidFile:
                return "El archivo no es un Excel válido (.xlsx)."
            case .missingSheet:
                return "No se encontró la hoja de datos en el archivo Excel."
            }
        }
    }
}

// MARK: - Shared Strings Parser

private class SharedStringsParser: NSObject, XMLParserDelegate {
    private var strings: [String] = []
    private var currentText = ""
    private var inSI = false
    private var inT = false

    func parse(_ data: Data) -> [String] {
        let parser = XMLParser(data: data)
        parser.delegate = self
        parser.parse()
        return strings
    }

    func parser(_ parser: XMLParser, didStartElement elementName: String,
                namespaceURI: String?, qualifiedName: String?,
                attributes: [String: String] = [:]) {
        if elementName == "si" {
            inSI = true
            currentText = ""
        } else if elementName == "t" && inSI {
            inT = true
        }
    }

    func parser(_ parser: XMLParser, didEndElement elementName: String,
                namespaceURI: String?, qualifiedName: String?) {
        if elementName == "t" {
            inT = false
        } else if elementName == "si" {
            strings.append(currentText)
            inSI = false
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        if inT { currentText += string }
    }
}

// MARK: - Sheet Parser

private class SheetParser: NSObject, XMLParserDelegate {
    private var rows: [[String]] = []
    private var currentRow: [(col: Int, value: String)] = []
    private var currentValue = ""
    private var currentType = ""
    private var currentCol = 0
    private var inValue = false
    private var inInlineString = false
    private let sharedStrings: [String]

    init(sharedStrings: [String]) {
        self.sharedStrings = sharedStrings
    }

    func parse(_ data: Data) -> [[String]] {
        let parser = XMLParser(data: data)
        parser.delegate = self
        parser.parse()
        return rows
    }

    func parser(_ parser: XMLParser, didStartElement elementName: String,
                namespaceURI: String?, qualifiedName: String?,
                attributes: [String: String] = [:]) {
        switch elementName {
        case "row":
            currentRow = []
        case "c":
            currentType = attributes["t"] ?? ""
            currentValue = ""
            currentCol = columnIndex(from: attributes["r"] ?? "")
        case "v":
            inValue = true
        case "t" where currentType == "inlineStr":
            inInlineString = true
        default:
            break
        }
    }

    func parser(_ parser: XMLParser, didEndElement elementName: String,
                namespaceURI: String?, qualifiedName: String?) {
        switch elementName {
        case "v":
            inValue = false
        case "t":
            inInlineString = false
        case "c":
            let resolved: String
            if currentType == "s", let idx = Int(currentValue), idx < sharedStrings.count {
                resolved = sharedStrings[idx]
            } else {
                resolved = currentValue
            }
            currentRow.append((col: currentCol, value: resolved))
        case "row":
            if !currentRow.isEmpty {
                let maxCol = currentRow.map(\.col).max() ?? 0
                var row = Array(repeating: "", count: maxCol + 1)
                for entry in currentRow {
                    row[entry.col] = entry.value
                }
                rows.append(row)
            }
        default:
            break
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        if inValue || inInlineString {
            currentValue += string
        }
    }

    private func columnIndex(from ref: String) -> Int {
        var index = 0
        for char in ref where char.isLetter {
            guard let ascii = char.asciiValue,
                  let baseA = Character("A").asciiValue else { continue }
            index = index * 26 + Int(ascii - baseA) + 1
        }
        return max(0, index - 1)
    }
}
