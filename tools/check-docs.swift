// Checks that the documentation and the configuration of the coding agents lead somewhere: links, headings, files named,
// index, globs of the rules, names and descriptions of the skills and agents. Run from the root of the project:
// swift tools/check-docs.swift
import Foundation

let files = FileManager.default
var wrong: [String] = []

func read(_ path: String) -> String { (try? String(contentsOfFile: path, encoding: .utf8)) ?? "" }

func walk(_ folder: String) -> [String] {
    let paths = files.enumerator(atPath: folder)?.compactMap { $0 as? String } ?? []
    return paths.map { "\(folder)/\($0)" }.filter { path in
        var isFolder: ObjCBool = false
        return files.fileExists(atPath: path, isDirectory: &isFolder) && !isFolder.boolValue
            && !path.contains("/.build/")
    }.sorted()
}

func matches(_ pattern: String, in text: String) -> [[String]] {
    let regex = try! NSRegularExpression(pattern: pattern, options: [.anchorsMatchLines])
    return regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).map { match in
        (0..<match.numberOfRanges).map { Range(match.range(at: $0), in: text).map { String(text[$0]) } ?? "" }
    }
}

/// The text without its blocks of code, whose comments look like headings and whose paths are examples.
func prose(_ path: String) -> String {
    read(path).replacingOccurrences(of: "(?ms)^\\s*```.*?^\\s*```$", with: "", options: .regularExpression)
}

/// The anchors GitHub gives to the headings of a page.
func anchors(_ path: String) -> Set<String> {
    Set(
        matches("^#{1,6} (.+)$", in: prose(path)).map {
            $0[1].lowercased().replacingOccurrences(of: "[^\\p{L}\\p{N} _-]", with: "", options: .regularExpression)
                .replacingOccurrences(of: " ", with: "-")
        })
}

func leads(to target: String, from folder: String) -> Bool {
    let parts = target.split(separator: "#", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
    let path = folder.isEmpty ? parts[0] : "\(folder)/\(parts[0])"
    return files.fileExists(atPath: path) && (parts.count == 1 || anchors(path).contains(parts[1]))
}

func header(_ path: String) -> String {
    let parts = read(path).components(separatedBy: "---\n")
    return parts.count < 3 ? "" : parts[1]
}

func regex(ofGlob glob: String) -> String {
    let escaped = NSRegularExpression.escapedPattern(for: glob).replacingOccurrences(of: "\\/", with: "/")
    return "^"
        + escaped.replacingOccurrences(of: "\\*\\*/", with: "(.+/)?").replacingOccurrences(of: "\\*", with: "[^/]*")
        + "$"
}

guard files.fileExists(atPath: "AGENTS.md") else {
    print("Run it from the root of the project.")
    exit(2)
}

let pages = walk("docs").filter { $0.hasSuffix(".md") }
let agentFiles = walk(".claude").filter { $0.hasSuffix(".md") && !$0.contains("/worktrees/") }
let code = ["App", "Packages"].flatMap(walk)
// Folders whose files must exist when a page names them; those of the app count once they are created.
let checkedFolders = ["docs", "tools", ".claude"] + ["App", "Packages"].filter { files.fileExists(atPath: $0) }

for document in ["README.md", "AGENTS.md", "DOCUMENTATION.md", "TODO.md"] + pages + agentFiles {
    let text = prose(document)
    let folder = (document as NSString).deletingLastPathComponent
    for link in matches("\\]\\(([^)\\s]+)\\)", in: text).map({ $0[1] }) where !link.contains("://") {
        let found =
            link.hasPrefix("#") ? anchors(document).contains(String(link.dropFirst())) : leads(to: link, from: folder)
        if !found { wrong.append("\(document): the link \(link) leads nowhere") }
    }
    for name in matches("`([^`\\s]+/[^`\\s]*)`", in: text).map({ $0[1] })
    where checkedFolders.contains(String(name.split(separator: "/")[0]))
        && name.rangeOfCharacter(from: .init(charactersIn: "<>*")) == nil
    {
        if !leads(to: name, from: "") { wrong.append("\(document): \(name) does not exist") }
    }
}

let index = read("DOCUMENTATION.md")
for page in pages where !index.contains("](\(page))") { wrong.append("DOCUMENTATION.md: \(page) is missing") }

/// Its tables alone: a rule or a skill named in a sentence is not in the index.
let instructions = read("AGENTS.md").split(separator: "\n").filter { $0.hasPrefix("|") }.joined(separator: "\n")
for rule in walk(".claude/rules") where rule.hasSuffix(".md") {
    if !instructions.contains("`\(rule)`") { wrong.append("AGENTS.md: \(rule) is missing from its table") }
    let globs = matches("^\\s+- \"(.+)\"$", in: header(rule)).map { $0[1] }
    if globs.isEmpty { wrong.append("\(rule): no paths") }
    for glob in globs where !code.isEmpty && !code.contains(where: { !matches(regex(ofGlob: glob), in: $0).isEmpty }) {
        wrong.append("\(rule): nothing matches \(glob)")
    }
}

let skills = walk(".claude/skills").filter { $0.hasSuffix("/SKILL.md") }
    .map { ($0, (($0 as NSString).deletingLastPathComponent as NSString).lastPathComponent, "`/") }
let agents = walk(".claude/agents").filter { $0.hasSuffix(".md") }
    .map { ($0, (($0 as NSString).lastPathComponent as NSString).deletingPathExtension, "`") }
for (path, name, mark) in skills + agents {
    let head = header(path)
    let description = matches("^description: \"(.+)\"$", in: head).first?[1] ?? ""
    if !head.contains("name: \(name)\n") { wrong.append("\(path): its name is not \(name)") }
    if description.isEmpty || description.count > 1536 {
        wrong.append("\(path): description empty or over 1536 characters")
    }
    if mark == "`/", !head.contains("disable-model-invocation: true"), !description.hasPrefix("Use ") {
        wrong.append("\(path): its description does not start with when to use it")
    }
    if !instructions.contains("\(mark)\(name)`") { wrong.append("AGENTS.md: \(name) is missing from its table") }
}

if code.isEmpty { print("No code yet: the paths of App/ and Packages/ and the globs of the rules are not checked.") }
for problem in wrong { print(problem) }
print(wrong.isEmpty ? "Documentation and agents: ok" : "\(wrong.count) to correct")
exit(wrong.isEmpty ? 0 : 1)
