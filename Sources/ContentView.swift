import SwiftUI

struct ContentView: View {
    @State private var selectedLanguage = "Python"
    @State private var codeText = """
    def greet(name):
        return f"أهلاً {name}! بايثون يعمل أوفلاين بالكامل"

    print(greet("فارس"))
    for i in range(1, 4):
        print("الخطوة:", i)
    """
    @State private var outputText = "وضع الأوفلاين جاهز (بدون إنترنت)."
    @State private var isRunning = false

    let languages = ["Python", "JavaScript"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                HStack {
                    Picker("اللغة", selection: $selectedLanguage) {
                        ForEach(languages, id: \.self) { lang in
                            Text(lang).tag(lang)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: selectedLanguage) { _, newLang in
                        if newLang == "JavaScript" && codeText.contains("def greet") {
                            codeText = """
                            function greet(name) {
                                return "أهلاً " + name + "! JS يعمل أوفلاين";
                            }
                            console.log(greet("فارس"));
                            """
                        } else if newLang == "Python" && codeText.contains("function greet") {
                            codeText = """
                            def greet(name):
                                return f"أهلاً {name}! بايثون يعمل أوفلاين بالكامل"

                            print(greet("فارس"))
                            """
                        }
                    }

                    Button {
                        runCodeOffline()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: isRunning ? "hourglass" : "play.fill")
                            Text("تشغيل")
                        }
                        .bold()
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                    .disabled(isRunning)
                }
                .padding(.horizontal)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(["    ", "(", ")", ":", ";", "=", "\"", "'", "[", "]", "{", "}"], id: \.self) { sym in
                            Button(sym == "    " ? "Tab" : sym) {
                                codeText += sym
                            }
                            .font(.system(.footnote, design: .monospaced))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color(.systemGray5))
                            .cornerRadius(6)
                        }
                    }
                    .padding(.horizontal)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("المحرر (\(selectedLanguage) - Offline)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                        Button("مسح الكود") {
                            codeText = ""
                        }
                        .font(.caption)
                        .foregroundColor(.red)
                    }

                    TextEditor(text: $codeText)
                        .font(.system(.body, design: .monospaced))
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .padding(8)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )
                }
                .padding(.horizontal)

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("المخرجات (Console)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                        Button("مسح النتائج") {
                            outputText = ""
                        }
                        .font(.caption)
                    }

                    ScrollView {
                        Text(outputText)
                            .font(.system(.footnote, design: .monospaced))
                            .foregroundColor(.green)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                    }
                    .frame(height: 170)
                    .background(Color.black)
                    .cornerRadius(10)
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .navigationTitle("Offline Code Runner")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    func runCodeOffline() {
        isRunning = true
        let source = codeText
        let lang = selectedLanguage

        DispatchQueue.global(qos: .userInitiated).async {
            let result: String
            if lang == "JavaScript" {
                result = OfflinePythonEngine.shared.executeJavaScript(source)
            } else {
                result = OfflinePythonEngine.shared.executePython(source)
            }
            DispatchQueue.main.async {
                outputText = result
                isRunning = false
            }
        }
    }
}
