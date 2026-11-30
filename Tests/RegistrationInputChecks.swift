import Foundation

enum RegistrationInputChecks {
  static func run() throws {
    let resolver = try RegistrationDomainResolver.load(
      from: Bundle.main.url(forResource: "registration-public-suffixes", withExtension: "dat"))
    expect(
      try RegistrationDomainResolver.bundled.get().registrableDomain(for: "www.example.com")
        == "example.com", "正式入口与测试使用同一份内置规则")
    let cases = [
      ("www.example.com", "example.com"),
      ("wx.example.com", "example.com"),
      ("wx.example.net", "example.net"),
      ("a.b.example.com.cn", "example.com.cn"),
      ("https://API.Example.CO.UK:8443/path?x=1#section", "example.co.uk"),
      ("example.co.uk", "example.co.uk"),
      (" www.example.com. ", "example.com"),
      ("http://api.example.com/path", "example.com"),
      ("www.食狮.公司.cn", "xn--85x722f.xn--55qx5d.cn"),
      ("www.xn--85x722f.xn--55qx5d.cn", "xn--85x722f.xn--55qx5d.cn"),
      ("a.b.ck", "a.b.ck"),
      ("a.www.ck", "www.ck"),
      ("www.ck", "www.ck"),
      ("a.city.kawasaki.jp", "city.kawasaki.jp"),
      ("a.b.kawasaki.jp", "a.b.kawasaki.jp"),
      ("project.github.io", "github.io"),
      ("project.blogspot.com", "blogspot.com"),
    ]
    for (input, expected) in cases {
      expect(try resolver.registrableDomain(for: input) == expected, "注册主域识别不正确：\(input)")
    }
    for input in [
      "co.uk", "com.cn", "a.ck", "example.invalid", "a.example.invalid", "localhost",
      "127.0.0.1", "https://[::1]", "api.example.local", "example.com\r\nother",
      "https://user:password@example.com", "ftp://example.com", "a..example.com", "-a.example.com",
    ] {
      expect((try? resolver.registrableDomain(for: input)) == nil, "不可识别输入不应被猜测：\(input)")
    }
    let identities = try ["www.example.com", "api.example.com", "example.com"].map {
      try resolver.registrableDomain(for: $0)
    }
    expect(Set(identities).count == 1, "不同子域名必须使用相同注册身份去重")
    // 完整主机解析不得提取主域，否则会破坏服务发现、响应身份和历史记录。
    expect(try RegistrationInput.parse("sub.example.com") == "sub.example.com", "保留历史主机身份")
    expect(
      RegistrationHTTPClient.isPublicHTTPS(URL(string: "https://rdap.example.com")!), "RDAP 子域服务仍可用"
    )
    expect(
      WHOISParser.server(in: "whois: whois.example.com") == "whois.example.com", "WHOIS 子域服务不被截断")
    expect(
      try DomainInput.parseEndpoint("https://api.example.com:8443/path").hostname
        == "api.example.com",
      "TLS 端点仍保留子域名")
    expect((try? RegistrationDomainResolver.load(from: nil)) == nil, "缺少规则时明确失败")
    for invalid in ["", "// 只有注释", "com\nfoo/bar", "com\n*.*.cn", "com\n!cn"] {
      expect((try? RegistrationDomainResolver(rules: invalid)) == nil, "损坏规则不能静默跳过")
    }
    let longest = try RegistrationDomainResolver(rules: "com\ncn\n公司.cn\n*.ck\n!www.ck")
    expect(
      try longest.registrableDomain(for: "a.食狮.公司.cn") == "xn--85x722f.xn--55qx5d.cn",
      "最长规则匹配与 Unicode 规则保持一致")
    print("注册主域识别、多级后缀、通配例外、国际化与服务地址隔离检查通过")
  }
  private static func expect(_ condition: Bool, _ message: String) {
    precondition(condition, message)
  }
}
