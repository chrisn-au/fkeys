import AppIntents
import Foundation

struct FKeysIntent: AppIntent {
    static var title: LocalizedStringResource = "FKeys Control"
    static var description: IntentDescription = "Trigger a media control action"
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Action")
    var action: String

    init() {
        self.action = ""
    }

    init(action: String) {
        self.action = action
    }

    func perform() async throws -> some IntentResult {
        if let controlAction = SystemControls.Action(rawValue: action) {
            SystemControls.postAction(controlAction)
        }
        return .result()
    }
}
