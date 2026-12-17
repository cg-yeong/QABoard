import Domain
import SwiftUI

/// 암기 세션 화면. 카드를 한 장씩 뒤집어 보며 셀프 채점하고, 끝나면 결과를 보여준다.
struct StudyView: View {
    /// 이만큼 넘게 옆으로 끌면 채점한다.
    private static let swipeThreshold: CGFloat = 100

    @State private var viewModel: StudyViewModel
    /// 카드를 옆으로 끈 거리. 오른쪽(+)은 알았다, 왼쪽(-)은 몰랐다
    @State private var dragOffset: CGFloat = 0
    @Environment(\.dismiss) private var dismiss

    init(viewModel: StudyViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            content
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .navigationTitle(Text(verbatim: viewModel.uiState.title))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { toolbarContent }
        }
        .task { await viewModel.start() }
        .onChange(of: viewModel.uiState.isClosed) { _, isClosed in
            if isClosed { dismiss() }
        }
        .alert(failureTitle, isPresented: isFailurePresented) {
            Button { viewModel.dismissFailure() } label: { Text("확인", bundle: .module) }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.uiState.phase {
        case .loading:
            ProgressView()
        case .studying(let card):
            studying(card)
        case .finished(let summary):
            summaryView(summary)
        }
    }

    // MARK: - 카드

    private func studying(_ card: Card) -> some View {
        VStack(spacing: 24) {
            Text(verbatim: "\(viewModel.uiState.position) / \(viewModel.uiState.total)")
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(.secondary)
                .accessibilityIdentifier(AccessibilityID.Study.progress)

            StudyCardView(card: card, isFlipped: viewModel.uiState.isFlipped, dragOffset: dragOffset)
                .id(card.id)
                .offset(x: dragOffset)
                .rotationEffect(.degrees(Double(dragOffset) / 20))
                .onTapGesture { flip() }
                .gesture(swipeToGrade)
                .accessibilityElement(children: .contain)
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { flip() }
                .accessibilityIdentifier(AccessibilityID.Study.card)

            gradeButtons
        }
    }

    private var gradeButtons: some View {
        HStack(spacing: 16) {
            Button { grade(.unknown) } label: {
                Label { Text("몰랐다", bundle: .module) } icon: { Image(systemName: "xmark") }
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .tint(.red)
            .disabled(!viewModel.uiState.canGrade)
            .accessibilityIdentifier(AccessibilityID.Study.unknownButton)

            Button { grade(.known) } label: {
                Label { Text("알았다", bundle: .module) } icon: { Image(systemName: "checkmark") }
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
            .disabled(!viewModel.uiState.canGrade)
            .accessibilityIdentifier(AccessibilityID.Study.knownButton)
        }
        .controlSize(.large)
    }

    private var swipeToGrade: some Gesture {
        DragGesture(minimumDistance: 20)
            .onChanged { value in
                // 채점할 수 없으면 조금만 따라오게 해서 넘길 수 없다는 것을 보여준다.
                let width = value.translation.width
                dragOffset = viewModel.uiState.canGrade ? width : width / 4
            }
            .onEnded { value in
                let width = value.translation.width
                if viewModel.uiState.canGrade, abs(width) > Self.swipeThreshold {
                    grade(width > 0 ? .known : .unknown)
                } else {
                    withAnimation(.spring) { dragOffset = 0 }
                }
            }
    }

    private func flip() {
        withAnimation(.spring(duration: 0.5)) { viewModel.flip() }
    }

    private func grade(_ result: ReviewResult) {
        Task {
            await viewModel.grade(result)
            dragOffset = 0
        }
    }

    // MARK: - 결과

    private func summaryView(_ summary: StudyUiState.Summary) -> some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "checkmark.seal")
                .font(.system(size: 56))
                .foregroundStyle(.tint)
            Text("세션을 마쳤습니다", bundle: .module)
                .font(.title2.bold())
            HStack(spacing: 40) {
                count(summary.knownCount, color: .green, id: AccessibilityID.Study.knownCount) {
                    Text("알았다", bundle: .module)
                }
                count(summary.unknownCount, color: .red, id: AccessibilityID.Study.unknownCount) {
                    Text("몰랐다", bundle: .module)
                }
            }
            Spacer()
            if viewModel.uiState.canRetryUnknown {
                Button { viewModel.retryUnknown() } label: {
                    Text("몰랐던 카드만 다시", bundle: .module).frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier(AccessibilityID.Study.retryUnknownButton)
            }
            Button { viewModel.close() } label: {
                Text("끝내기", bundle: .module).frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier(AccessibilityID.Study.doneButton)
        }
        .controlSize(.large)
    }

    private func count(_ value: Int, color: Color, id: String, @ViewBuilder title: () -> Text) -> some View {
        VStack(spacing: 4) {
            Text(verbatim: "\(value)")
                .font(.largeTitle.bold().monospacedDigit())
                .foregroundStyle(color)
            title()
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(id)
    }

    // MARK: - 툴바

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button { viewModel.close() } label: {
                Label { Text("닫기", bundle: .module) } icon: { Image(systemName: "xmark") }
            }
            .accessibilityIdentifier(AccessibilityID.Study.closeButton)
        }
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                Toggle(isOn: allowsGradingBeforeFlip) {
                    Text("뒤집기 전에도 채점", bundle: .module)
                }
                .accessibilityIdentifier(AccessibilityID.Study.gradeBeforeFlipToggle)
            } label: {
                Label { Text("더 보기", bundle: .module) } icon: { Image(systemName: "ellipsis") }
            }
            .accessibilityIdentifier(AccessibilityID.Study.menuButton)
        }
    }

    private var allowsGradingBeforeFlip: Binding<Bool> {
        Binding(
            get: { viewModel.uiState.allowsGradingBeforeFlip },
            set: { allows in viewModel.setAllowsGradingBeforeFlip(allows) }
        )
    }

    // MARK: - 실패 알림

    private var isFailurePresented: Binding<Bool> {
        Binding(
            get: { viewModel.uiState.failure != nil },
            set: { isPresented in if !isPresented { viewModel.dismissFailure() } }
        )
    }

    private var failureTitle: Text {
        switch viewModel.uiState.failure {
        case .load: Text("카드를 불러오지 못했습니다.", bundle: .module)
        case .save: Text("채점을 저장하지 못했습니다.", bundle: .module)
        case nil: Text(verbatim: "")
        }
    }
}

/// 앞면(질문)과 뒷면(정답)을 가진 카드. 뒤집으면 세로축으로 돈다.
private struct StudyCardView: View {
    let card: Card
    let isFlipped: Bool
    /// 끄는 방향에 따라 테두리 색으로 채점 결과를 미리 보여준다.
    let dragOffset: CGFloat

    var body: some View {
        ZStack {
            face(card.question, id: AccessibilityID.Study.question) {
                Text("질문", bundle: .module)
            }
            .opacity(isFlipped ? 0 : 1)
            .accessibilityHidden(isFlipped)

            face(card.answer, id: AccessibilityID.Study.answer) {
                Text("정답", bundle: .module)
            }
            .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
            .opacity(isFlipped ? 1 : 0)
            .accessibilityHidden(!isFlipped)
        }
        .rotation3DEffect(.degrees(isFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0), perspective: 0.5)
    }

    private func face(_ text: String, id: String, @ViewBuilder caption: () -> Text) -> some View {
        VStack(spacing: 12) {
            caption()
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(verbatim: text)
                .font(.title2)
                .multilineTextAlignment(.center)
                .accessibilityIdentifier(id)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.background.secondary, in: .rect(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(swipeTint.opacity(min(abs(dragOffset) / 100, 1)), lineWidth: 4)
        }
    }

    private var swipeTint: Color {
        dragOffset >= 0 ? .green : .red
    }
}
