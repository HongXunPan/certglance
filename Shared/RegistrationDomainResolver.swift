import Foundation

// 仅用于新增注册监控；服务地址、响应身份和历史配置仍使用完整主机名校验。
struct RegistrationDomainResolver: Sendable {
  private let exact: Set<String>
  private let wildcards: Set<String>
  private let exceptions: Set<String>

  static let bundled: Result<Self, RegistrationLookupError> = {
    do {
      return .success(
        try load(
          from: Bundle.main.url(forResource: "registration-public-suffixes", withExtension: "dat")))
    } catch {
      return .failure(.message("内置域名后缀规则无法读取，请更新或重新安装 App；原输入已保留。"))
    }
  }()

  static func load(from url: URL?) throws -> Self {
    guard let url else { throw RegistrationLookupError.message("缺少内置域名后缀规则。") }
    let rules = try String(contentsOf: url, encoding: .utf8)
    let resolver = try Self(rules: rules)
    guard resolver.exact.contains("com"), resolver.exact.contains("co.uk"),
      resolver.exact.count + resolver.wildcards.count + resolver.exceptions.count >= 1_000
    else { throw RegistrationLookupError.message("内置域名后缀规则不完整。") }
    return resolver
  }

  init(rules: String) throws {
    guard rules.utf8.count <= 262_144 else {
      throw RegistrationLookupError.message("域名后缀规则过大。")
    }
    var exact: Set<String> = []
    var wildcards: Set<String> = []
    var exceptions: Set<String> = []
    for line in rules.split(whereSeparator: \.isNewline) {
      guard let token = line.split(whereSeparator: \.isWhitespace).first,
        !token.hasPrefix("//")
      else { continue }
      let rule = String(token)
      if rule.hasPrefix("!"), rule.dropFirst().contains(".") {
        exceptions.insert(try Self.canonicalRule(String(rule.dropFirst())))
      } else if rule.hasPrefix("*.") {
        wildcards.insert(try Self.canonicalRule(String(rule.dropFirst(2))))
      } else {
        exact.insert(try Self.canonicalRule(rule))
      }
    }
    guard !exact.isEmpty else { throw RegistrationLookupError.message("域名后缀规则为空。") }
    self.exact = exact
    self.wildcards = wildcards
    self.exceptions = exceptions
  }

  func registrableDomain(for input: String) throws -> String {
    let hostname = try RegistrationInput.parse(input)
    let labels = hostname.split(separator: ".")
    var suffixLength = 0
    var exceptionLength: Int?
    for index in labels.indices {
      let suffix = labels[index...].joined(separator: ".")
      let length = labels.count - index
      if exact.contains(suffix) { suffixLength = max(suffixLength, length) }
      if index > 0, wildcards.contains(suffix) {
        suffixLength = max(suffixLength, length + 1)
      }
      if exceptions.contains(suffix) {
        exceptionLength = max(exceptionLength ?? 0, length - 1)
      }
    }
    // 例外优先，其次取最长匹配；未知后缀不套用猜测用的默认通配规则。
    let publicSuffixLength = exceptionLength ?? suffixLength
    guard publicSuffixLength > 0 else {
      throw RegistrationLookupError.message("无法可靠识别注册主域名，请核对域名或更新 App；原输入已保留。")
    }
    guard labels.count > publicSuffixLength else {
      throw RegistrationLookupError.message("不能只填写公共后缀，请输入实际域名，例如 example.co.uk。")
    }
    return labels.suffix(publicSuffixLength + 1).joined(separator: ".")
  }

  private static func canonicalRule(_ rule: String) throws -> String {
    // 临时前缀让单标签后缀也复用现有完整主机名校验，同时保持 Unicode／Punycode 一致。
    let prefixed = "psl.\(rule)"
    guard let url = URL(string: "https://\(prefixed)"), url.user == nil, url.password == nil,
      url.port == nil, url.path.isEmpty, url.query == nil, url.fragment == nil,
      let hostname = url.host, hostname.hasPrefix("psl.")
    else { throw RegistrationLookupError.message("域名后缀规则格式损坏。") }
    do {
      return String(try DomainInput.normalize(hostname).dropFirst(4))
    } catch {
      throw RegistrationLookupError.message("域名后缀规则无法规范化：\(rule)。")
    }
  }
}
