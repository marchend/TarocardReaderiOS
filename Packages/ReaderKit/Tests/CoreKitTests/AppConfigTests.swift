import Testing

@testable import CoreKit

struct AppConfigTests {
    @Test func readsPresentKeys() throws {
        let config = AppConfig(info: ["AnthropicAPIKey": " sk-test ", "ElevenLabsAPIKey": "el-test"])
        #expect(try config.value(for: .anthropicAPIKey) == "sk-test")
        #expect(config.missingKeys.isEmpty)
    }

    @Test(arguments: [nil, "", "   ", "$(ANTHROPIC_API_KEY)"])
    func treatsAbsentEmptyAndUnexpandedAsMissing(raw: String?) {
        var info: [String: Any] = ["ElevenLabsAPIKey": "el-test"]
        info["AnthropicAPIKey"] = raw
        let config = AppConfig(info: info)
        #expect(config.missingKeys == [.anthropicAPIKey])
        #expect(throws: AppConfig.MissingKeyError(keys: [.anthropicAPIKey])) {
            try config.value(for: .anthropicAPIKey)
        }
    }

    @Test func missingKeyMessageSaysHowToFixIt() {
        let message = AppConfig.MissingKeyError(keys: [.anthropicAPIKey, .elevenLabsAPIKey]).description
        #expect(message.contains("ANTHROPIC_API_KEY, ELEVENLABS_API_KEY"))
        #expect(message.contains("Config/Secrets.example.xcconfig"))
    }
}
