import SwiftUI

/// Deck을 만들거나 이름을 바꿀 때 제목을 입력하는 시트
struct DeckEditorSheet: View {
    let editor: DeckListUiState.Editor
    let onTitleChange: @MainActor @Sendable (String) -> Void
    let onSave: () -> Void
    let onCancel: () -> Void

    @FocusState private var isTitleFocused: Bool

    var body: some View {
        NavigationStack {
            Form {
                TextField(text: title) { Text("제목", bundle: .module) }
                    .focused($isTitleFocused)
                    .submitLabel(.done)
                    .onSubmit { if editor.canSave { onSave() } }
                    .accessibilityIdentifier(AccessibilityID.DeckEditor.titleField)
            }
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: onCancel) { Text("취소", bundle: .module) }
                        .accessibilityIdentifier(AccessibilityID.DeckEditor.cancelButton)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(action: onSave) { Text("저장", bundle: .module) }
                        .disabled(!editor.canSave)
                        .accessibilityIdentifier(AccessibilityID.DeckEditor.saveButton)
                }
            }
            .onAppear { isTitleFocused = true }
        }
        .presentationDetents([.medium])
    }

    private var title: Binding<String> {
        Binding(get: { editor.title }, set: onTitleChange)
    }

    private var navigationTitle: Text {
        switch editor.mode {
        case .create: Text("새 문제모음", bundle: .module)
        case .rename: Text("이름 바꾸기", bundle: .module)
        }
    }
}
