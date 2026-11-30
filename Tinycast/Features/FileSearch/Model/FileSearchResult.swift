import Foundation

struct FileSearchResult: Identifiable, Equatable, Sendable {
    let id: String
    let url: URL
    let name: String
    let parentPath: String
    /// The enclosing folder's own name, which is what tells two same-named folders apart.
    let parentName: String
    let isDirectory: Bool

    var favoriteKey: String {
        URL(filePath: id, directoryHint: isDirectory ? .isDirectory : .notDirectory).absoluteString
    }

    init?(favoriteKey: String, homeDirectory: URL) {
        guard favoriteKey.hasPrefix("file:///"), let url = URL(string: favoriteKey),
            url.query == nil, url.fragment == nil
        else { return nil }
        self.init(url: url, isDirectory: url.hasDirectoryPath, homeDirectory: homeDirectory)
    }

    /// `url` is taken as given: index paths are already real, and standardizing one costs a stat.
    init(url: URL, isDirectory: Bool, homeDirectory: URL) {
        let parent = url.deletingLastPathComponent()
        self.id = url.path
        self.url = url
        self.name = url.lastPathComponent
        self.parentPath = Self.abbreviate(
            parent.path, homePath: homeDirectory.path)
        // A directory URL may keep a trailing slash, so `/Applications` must not parent itself.
        self.parentName = Self.enclosingFolderName(url.path)
        self.isDirectory = isDirectory
    }

    /// The folder that contains `path`, or empty when that folder is the disk root.
    private static func enclosingFolderName(_ path: String) -> String {
        var path = path
        if path.count > 1, path.hasSuffix("/") { path.removeLast() }
        guard let slash = path.lastIndex(of: "/"), slash != path.startIndex else { return "" }
        let parent = path[..<slash]
        guard let nameStart = parent.lastIndex(of: "/") else { return String(parent) }
        return String(parent[parent.index(after: nameStart)...])
    }

    private static func abbreviate(_ path: String, homePath: String) -> String {
        if path == homePath { return "~" }
        guard path.hasPrefix(homePath + "/") else { return path }
        return "~" + path.dropFirst(homePath.count)
    }
}
