import SwiftUI

// 添加表单与假数据预览共用内容；保存和网络请求仍由界面模型负责。
struct RegistrationInputFields: View {
  @Binding var input: String
  let resolvedDomain: String?
  let error: String?
  let submit: () -> Void
  @FocusState private var focused: Bool

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      Text("域名或网址").font(.headline)
      TextField("例如 www.example.com 或 https://api.example.co.uk", text: $input)
        .textFieldStyle(.roundedBorder)
        .accessibilityLabel("注册监控的域名或网址")
        .focused($focused)
        .onSubmit(submit)
      Text("支持主域名、子域名及 HTTP(S) 网址，自动提取注册主域名；不会新增 HTTPS 端点。")
        .font(.caption)
        .foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
      Group {
        if let resolvedDomain {
          Text("将监控：\(resolvedDomain)")
            .textSelection(.enabled)
        } else {
          Text("识别成功后将在这里显示要监控的注册主域名。")
            .foregroundStyle(.secondary)
        }
      }
      .frame(minHeight: 32, alignment: .leading)
      .fixedSize(horizontal: false, vertical: true)
      if let error {
        Text(error).foregroundStyle(.red).fixedSize(horizontal: false, vertical: true)
      }
    }
    .onAppear { focused = true }
  }
}
