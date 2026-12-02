import Foundation
import JavaScriptCore
#if canImport(Python)
import Python
#endif
#if canImport(PythonKit)
import PythonKit
#endif

final class OfflinePythonEngine {
    static let shared = OfflinePythonEngine()
    private var isInitialized = false

    private init() {}

    func bootstrap() {
        guard !isInitialized else { return }
        #if canImport(Python)
        if let stdLibPath = Bundle.main.path(forResource: "python-stdlib", ofType: nil) {
            setenv("PYTHONHOME", stdLibPath, 1)
            setenv("PYTHONPATH", "\(stdLibPath):\(stdLibPath)/lib-dynload", 1)
        }
        Py_Initialize()
        isInitialized = true
        #endif
    }

    func executePython(_ code: String) -> String {
        bootstrap()
        #if canImport(PythonKit)
        do {
            let sys = try Python.attemptImport("sys")
            let io = try Python.attemptImport("io")
            let buffer = io.StringIO()
            let oldStdout = sys.stdout
            let oldStderr = sys.stderr
            sys.stdout = buffer
            sys.stderr = buffer

            defer {
                sys.stdout = oldStdout
                sys.stderr = oldStderr
            }

            let builtins = Python.builtins
            let globals = Python.dict()
            globals["__builtins__"] = builtins
            builtins.exec(code, globals)

            let output = String(buffer.getvalue()) ?? ""
            return output.isEmpty ? "تم تنفيذ كود بايثون بنجاح (بدون مخرجات)." : output
        } catch {
            return "خطأ في بايثون:\n\(error)"
        }
        #else
        return "حزمة PythonKit غير مدمجة في هذا البناء."
        #endif
    }

    func executeJavaScript(_ script: String) -> String {
        let context = JSContext()
        var logs: [String] = []

        let logBlock: @convention(block) (String) -> Void = { msg in
            logs.append(msg)
        }
        context?.setObject(logBlock, forKeyedSubscript: "print" as NSString)

        let consoleObj = JSValue(newObjectIn: context)
        consoleObj?.setObject(logBlock, forKeyedSubscript: "log" as NSString)
        context?.setObject(consoleObj, forKeyedSubscript: "console" as NSString)

        context?.exceptionHandler = { _, exception in
            logs.append("Error: \(exception?.toString() ?? "Unknown error")")
        }

        let result = context?.evaluateScript(script)
        if let val = result?.toString(), val != "undefined", logs.isEmpty {
            logs.append(val)
        }
        return logs.isEmpty ? "تم التنفيذ بدون مخرجات." : logs.joined(separator: "\n")
    }
}
