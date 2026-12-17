import Foundation

/// 화면 요소의 접근성 ID. UI 테스트 타깃이 이 파일을 함께 컴파일하므로 다른 파일에 의존하지 않는다.
public enum AccessibilityID {
    public enum DeckList {
        public static let addButton = "deckList.addButton"
        public static let emptyState = "deckList.emptyState"
        public static let renameButton = "deckList.renameButton"
        public static let deleteButton = "deckList.deleteButton"
        public static let confirmDeleteButton = "deckList.confirmDeleteButton"
        public static let rowPrefix = "deckList.row."

        public static func row(_ id: UUID) -> String {
            rowPrefix + id.uuidString
        }
    }

    public enum DeckEditor {
        public static let titleField = "deckEditor.titleField"
        public static let saveButton = "deckEditor.saveButton"
        public static let cancelButton = "deckEditor.cancelButton"
    }

    public enum DeckDetail {
        public static let addButton = "deckDetail.addButton"
        public static let editButton = "deckDetail.editButton"
        public static let emptyState = "deckDetail.emptyState"
        public static let deleteButton = "deckDetail.deleteButton"
        public static let studyButton = "deckDetail.studyButton"
        public static let studyInOrderButton = "deckDetail.studyInOrderButton"
        public static let studyShuffledButton = "deckDetail.studyShuffledButton"
        public static let rowPrefix = "deckDetail.row."

        public static func row(_ id: UUID) -> String {
            rowPrefix + id.uuidString
        }
    }

    public enum CardEditor {
        public static let questionField = "cardEditor.questionField"
        public static let answerField = "cardEditor.answerField"
        public static let saveButton = "cardEditor.saveButton"
        public static let closeButton = "cardEditor.closeButton"
        public static let addedCount = "cardEditor.addedCount"
    }

    public enum Study {
        public static let card = "study.card"
        public static let question = "study.question"
        public static let answer = "study.answer"
        public static let progress = "study.progress"
        public static let knownButton = "study.knownButton"
        public static let unknownButton = "study.unknownButton"
        public static let closeButton = "study.closeButton"
        public static let menuButton = "study.menuButton"
        public static let gradeBeforeFlipToggle = "study.gradeBeforeFlipToggle"
        public static let knownCount = "study.knownCount"
        public static let unknownCount = "study.unknownCount"
        public static let retryUnknownButton = "study.retryUnknownButton"
        public static let doneButton = "study.doneButton"
    }
}
