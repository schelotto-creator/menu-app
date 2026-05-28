import Foundation

struct DatabaseBackup {

    private static let maxBackups = 3
    private static let storeName = "default.store"
    private static let walSuffix = "-wal"
    private static let shmSuffix = "-shm"

    private static var storeURL: URL {
        URL.applicationSupportDirectory.appending(path: storeName)
    }

    private static var backupDirectory: URL {
        URL.applicationSupportDirectory.appending(path: "Backups")
    }

    static func backupBeforeOpen() {
        let fm = FileManager.default
        let storeFile = storeURL

        guard fm.fileExists(atPath: storeFile.path(percentEncoded: false)) else { return }

        let backupDir = backupDirectory
        try? fm.createDirectory(at: backupDir, withIntermediateDirectories: true)

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let timestamp = formatter.string(from: Date())
        let destDir = backupDir.appending(path: timestamp)

        do {
            try fm.createDirectory(at: destDir, withIntermediateDirectories: true)

            let base = storeFile.path(percentEncoded: false)
            let filesToCopy = [base, base + walSuffix, base + shmSuffix]

            for path in filesToCopy {
                guard fm.fileExists(atPath: path) else { continue }
                let fileName = URL(filePath: path).lastPathComponent
                try fm.copyItem(
                    at: URL(filePath: path),
                    to: destDir.appending(path: fileName)
                )
            }
        } catch {
            // Best-effort backup — don't block app launch
        }

        pruneOldBackups()
    }

    static var backupPath: String {
        backupDirectory.path(percentEncoded: false)
    }

    private static func pruneOldBackups() {
        let fm = FileManager.default
        let backupDir = backupDirectory

        guard let contents = try? fm.contentsOfDirectory(
            at: backupDir,
            includingPropertiesForKeys: [.creationDateKey],
            options: [.skipsHiddenFiles]
        ) else { return }

        let sorted = contents.sorted {
            let d1 = (try? $0.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? .distantPast
            let d2 = (try? $1.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? .distantPast
            return d1 > d2
        }

        for old in sorted.dropFirst(maxBackups) {
            try? fm.removeItem(at: old)
        }
    }
}
