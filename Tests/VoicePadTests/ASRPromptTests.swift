import Foundation
import Testing

@testable import VoicePad

@Suite("ASRPrompt")
struct ASRPromptTests {
    @Test("Starts with the simplified-Chinese punctuation hint")
    func startsWithStyleHint() {
        let prompt = ASRPrompt.build()
        #expect(prompt.hasPrefix("简体中文，标点完整"))
    }

    @Test("Includes the domain terms that broke without a prompt")
    func includesBaseTerms() {
        let prompt = ASRPrompt.build()
        for term in ["VoicePad", "Magpie", "Qwen3-ASR", "CER", "config schema"] {
            #expect(prompt.contains(term))
        }
    }

    /// Chinese names are the whole reason the prompt exists (docs/eval-asr-prompt.md): the
    /// acoustic model gets 东方君信 wrong as 东方军信, and neither the rewriter nor an alias
    /// table can recover the right characters. They therefore ride in the same budget as the
    /// Latin terms instead of being filtered out by script.
    @Test("Adds the vocabulary, Latin terms and Chinese names alike")
    func mergesVocabulary() {
        let prompt = ASRPrompt.build(vocabulary: ["盛冠达", "OpenAI", "火富牛"])
        #expect(prompt.contains("OpenAI"))
        #expect(prompt.contains("盛冠达"))
        #expect(prompt.contains("火富牛"))
    }

    @Test("Stays inside Whisper's prompt budget")
    func respectsLengthCap() {
        let huge = (0..<200).map { "term\($0)" }
        let prompt = ASRPrompt.build(vocabulary: huge)
        #expect(prompt.count <= 320)
    }

    @Test("Does not duplicate a term already in the base list")
    func noDuplicates() {
        let prompt = ASRPrompt.build(vocabulary: ["Magpie"])
        let occurrences = prompt.components(separatedBy: "Magpie").count - 1
        #expect(occurrences == 1)
    }
}
