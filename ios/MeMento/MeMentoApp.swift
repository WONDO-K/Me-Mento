// xcode: set sdk=iOS

import PencilKit
import SwiftUI

@main
struct MeMentoApp: App {
    var body: some Scene {
        WindowGroup {
            InkPrototypeView()
        }
    }
}

private struct InkPrototypeView: View {
    @AppStorage("ink.allowsFingerDrawing") private var allowsFingerDrawing = false
    @StateObject private var editor = InkEditor()
    @StateObject private var placement = TextPlacement()

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 6) {
                    ForEach(InkTool.allCases, id: \.self) { tool in
                        inkOption(tool.rawValue, selected: editor.tool == tool) {
                            editor.tool = tool
                        } icon: {
                            Image(systemName: tool.symbol)
                        }
                    }

                    Divider().frame(height: 24).padding(.horizontal, 4)

                    ColorPicker("색상", selection: $editor.inkColor, supportsOpacity: false)
                        .labelsHidden()
                        .frame(width: 44, height: 44)
                        .disabled(editor.tool == .eraser)

                    HStack(spacing: 2) {
                        ForEach(InkWidth.allCases, id: \.self) { width in
                            inkOption("굵기: \(width.rawValue)", selected: editor.inkWidth == width) {
                                editor.inkWidth = width
                            } icon: {
                                Capsule().frame(width: 21, height: width.indicatorHeight)
                            }
                        }
                    }
                    .disabled(editor.tool == .eraser)

                    Spacer(minLength: 0)
                }

                HStack(spacing: 8) {
                    Toggle("손가락 필기", isOn: $allowsFingerDrawing)
                        .fixedSize()

                    Spacer(minLength: 0)

                    inkAction("실행 취소", symbol: "arrow.uturn.backward") {
                        editor.canvas.undoManager?.undo()
                    }
                    inkAction("다시 실행", symbol: "arrow.uturn.forward") {
                        editor.canvas.undoManager?.redo()
                    }
                    inkAction(textActionLabel, symbol: textActionSymbol) {
                        editor.endTextEditing()
                        placement.isActive.toggle()
                    }
                    inkAction("저장", symbol: "square.and.arrow.down", action: editor.save)
                        .buttonStyle(.borderedProminent)
                }
            }
            .disabled(!editor.isReady)
            .padding()

            HStack {
                Text(placement.isActive ? "페이지에서 텍스트를 놓을 위치를 탭하세요." : editor.status)
                    .font(.footnote)
                    .accessibilityIdentifier("ink-status")
                Spacer()
                if editor.isReady {
                    Text("현재 획 \(editor.strokeCount)개")
                        .font(.footnote.monospacedDigit())
                        .accessibilityIdentifier("ink-stroke-count")
                } else {
                    Button("다시 불러오기", action: editor.load)
                }
            }
            .padding([.horizontal, .bottom])

            Divider()

            PencilCanvas(
                surface: editor.surface,
                settings: InkSettings(tool: editor.tool, color: editor.inkColor, width: editor.inkWidth),
                allowsFingerDrawing: allowsFingerDrawing,
                onFormatText: { [weak placement] in placement?.showsFormatting = true }
            )
            .allowsHitTesting(editor.isReady && !placement.isActive)
            .overlay {
                if placement.isActive {
                    Color.clear
                        .contentShape(Rectangle())
                        .gesture(SpatialTapGesture().onEnded { event in
                            placement.isActive = false
                            editor.placeText(at: event.location)
                        })
                        .accessibilityHidden(true)
                }
            }
        }
        .tint(.purple)
        .sheet(isPresented: $placement.showsFormatting) {
            TextBoxFormattingView(style: $editor.textStyle)
        }
        .task { editor.load() }
    }

    private var textActionLabel: String {
        if placement.isActive { return "텍스트 배치 취소" }
        return editor.textPosition == nil ? "텍스트 추가" : "텍스트 위치 변경"
    }

    private var textActionSymbol: String {
        if placement.isActive { return "xmark" }
        return editor.textPosition == nil ? "text.badge.plus" : "arrow.up.and.down.and.arrow.left.and.right"
    }

    private func inkOption<Icon: View>(
        _ label: String,
        selected: Bool,
        action: @escaping () -> Void,
        @ViewBuilder icon: () -> Icon
    ) -> some View {
        Button(action: action) {
            icon()
                .font(.title3)
                .frame(width: 44, height: 44)
                .background(
                    selected ? Color.purple.opacity(0.15) : Color.clear,
                    in: RoundedRectangle(cornerRadius: 9)
                )
                .foregroundStyle(selected ? Color.purple : Color.primary)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(selected ? .isSelected : [])
        .help(label)
    }

    private func inkAction(_ label: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .frame(minWidth: 30, minHeight: 36)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(label)
        .help(label)
    }
}

private final class TextPlacement: ObservableObject {
    @Published var isActive = false
    @Published var showsFormatting = false
}

@MainActor
private final class InkEditor: NSObject, ObservableObject, PKCanvasViewDelegate {
    let surface = InkCanvasSurface()
    var canvas: PKCanvasView { surface.canvas }
    @Published private(set) var textPosition: CGPoint?
    @Published var textStyle = TextBoxStyle() {
        didSet { surface.applyTextStyle(textStyle) }
    }
    @Published var tool: InkTool = .pen
    @Published var inkColor: Color = Color(uiColor: .label)
    @Published var inkWidth: InkWidth = .medium
    @Published private(set) var strokeCount = 0
    @Published private(set) var isReady = false
    @Published private(set) var status = "노트를 불러오는 중…"

    override init() {
        super.init()
        canvas.delegate = self
    }

    func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
        let count = canvasView.drawing.strokes.count
        if count != strokeCount {
            strokeCount = count
        }
    }

    func load() {
        guard !isReady else { return }
        do {
            let page = try InkPage.load()
            canvas.drawing = page.drawing
            surface.textView.text = page.text
            textStyle = page.textStyle ?? TextBoxStyle()
            if let size = page.textSize { surface.textSize = size }
            textPosition = page.textPosition
            surface.textPosition = textPosition
            strokeCount = canvas.drawing.strokes.count
            status = strokeCount == 0 && textPosition == nil
                ? "빈 페이지 · 작성 후 저장을 눌러주세요."
                : "저장한 노트를 복원했어요."
            isReady = true
        } catch {
            status = "노트를 불러오지 못했어요. 기존 파일을 보존했어요."
        }
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        surface.layoutText()
    }

    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        surface.layoutText()
    }

    func placeText(at point: CGPoint) {
        let position = surface.documentPosition(for: point)
        textPosition = position
        surface.textPosition = position
        surface.textView.becomeFirstResponder()
    }

    func endTextEditing() {
        surface.textView.resignFirstResponder()
    }

    func save() {
        endTextEditing()
        do {
            try InkPage.save(
                drawing: canvas.drawing,
                text: surface.textView.text,
                textPosition: textPosition,
                textSize: surface.textSize,
                textStyle: textStyle
            )
            status = "텍스트와 필기를 저장했어요."
        } catch {
            status = "저장하지 못했어요. 작성 내용은 화면에 남아 있으니 다시 시도해 주세요."
        }
    }
}

private enum InkTool: String, CaseIterable {
    case pen = "펜"
    case pencil = "연필"
    case marker = "형광펜"
    case eraser = "지우개"

    var symbol: String {
        switch self {
        case .pen: "pencil.tip"
        case .pencil: "pencil"
        case .marker: "highlighter"
        case .eraser: "eraser"
        }
    }
}

private enum InkWidth: String, CaseIterable {
    case thin = "얇게"
    case medium = "보통"
    case thick = "굵게"

    var indicatorHeight: CGFloat { 4 * scale }

    var scale: CGFloat {
        switch self {
        case .thin: 0.5
        case .medium: 1
        case .thick: 2
        }
    }
}

private struct InkSettings: Equatable {
    let tool: InkTool
    let color: Color
    let width: InkWidth

    func makeTool() -> any PKTool {
        let color = UIColor(color)
        switch tool {
        case .pen:
            return PKInkingTool(.pen, color: color, width: 5 * width.scale)
        case .pencil:
            return PKInkingTool(.pencil, color: color, width: 4 * width.scale)
        case .marker:
            return PKInkingTool(.marker, color: color, width: 16 * width.scale)
        case .eraser:
            return PKEraserTool(.vector)
        }
    }
}

private struct PencilCanvas: UIViewRepresentable {
    let surface: InkCanvasSurface
    let settings: InkSettings
    let allowsFingerDrawing: Bool
    let onFormatText: () -> Void

    final class Coordinator {
        var appliedSettings: InkSettings?
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> InkCanvasSurface { surface }

    func updateUIView(_ surface: InkCanvasSurface, context: Context) {
        surface.onFormatText = onFormatText
        let view = surface.canvas
        let policy: PKCanvasViewDrawingPolicy = allowsFingerDrawing ? .anyInput : .pencilOnly
        if view.drawingPolicy != policy {
            view.drawingPolicy = policy
        }
        if context.coordinator.appliedSettings != settings {
            view.tool = settings.makeTool()
            context.coordinator.appliedSettings = settings
        }
    }
}

private struct TextBoxStyle: Codable {
    var fontFamily = ""
    var fontSize: CGFloat = 17
    var textColor: StoredColor?
    var backgroundColor: StoredColor?
    var borderColor: StoredColor?
    var borderWidth: CGFloat = 1
    var cornerRadius: CGFloat = 8

    var font: UIFont {
        guard !fontFamily.isEmpty else { return .systemFont(ofSize: fontSize) }
        let familyFont = UIFont.fontNames(forFamilyName: fontFamily).first
        let namedFont = familyFont.flatMap { UIFont(name: $0, size: fontSize) }
        return UIFont(name: fontFamily, size: fontSize) ?? namedFont ?? .systemFont(ofSize: fontSize)
    }
}

private struct StoredColor: Codable {
    var red: CGFloat = 0
    var green: CGFloat = 0
    var blue: CGFloat = 0
    var alpha: CGFloat = 1

    init?(_ color: Color) {
        let resolved = UIColor(color).resolvedColor(with: UITraitCollection.current)
        guard resolved.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return nil }
    }

    var uiColor: UIColor { UIColor(red: red, green: green, blue: blue, alpha: alpha) }
}

private struct TextBoxFormattingView: View {
    private static let fontFamilies = UIFont.familyNames.sorted()

    @Binding var style: TextBoxStyle
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("텍스트 상자") {
                    ColorPicker("배경색", selection: color(\.backgroundColor, default: .secondarySystemBackground))
                    ColorPicker("테두리색", selection: color(\.borderColor, default: .separator))
                    Stepper("테두리 굵기 \(Int(style.borderWidth))", value: $style.borderWidth, in: 0...12)
                    Stepper("모서리 둥글기 \(Int(style.cornerRadius))", value: $style.cornerRadius, in: 0...32)
                    Text("상자 오른쪽 아래 손잡이를 끌어 크기를 바꿀 수 있어요.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Section("글자") {
                    Picker("글꼴", selection: $style.fontFamily) {
                        Text("시스템 기본").tag("")
                        ForEach(Self.fontFamilies, id: \.self) { family in
                            Text(family).tag(family)
                        }
                    }
                    Stepper("글자 크기 \(Int(style.fontSize))", value: $style.fontSize, in: 8...96)
                    ColorPicker("글자색", selection: color(\.textColor, default: .label))
                }
                Button("기본 서식으로 복원") { style = TextBoxStyle() }
            }
            .navigationTitle("텍스트 상자 서식")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("완료") { dismiss() }
                }
            }
        }
        .frame(idealWidth: 400, idealHeight: 500)
    }

    private func color(_ keyPath: WritableKeyPath<TextBoxStyle, StoredColor?>, default fallback: UIColor) -> Binding<Color> {
        Binding {
            Color(uiColor: style[keyPath: keyPath]?.uiColor ?? fallback)
        } set: { value in
            if let stored = StoredColor(value) { style[keyPath: keyPath] = stored }
        }
    }
}

private final class InkCanvasSurface: UIView {
    let canvas = PKCanvasView()
    let textView = UITextView()
    private let pageSize = CGSize(width: 1600, height: 2000)
    private let resizeHandle = UIView()
    private let formatButton = UIButton(type: .system)
    var onFormatText: (() -> Void)?
    private var resizeStart = CGSize.zero
    private var textStyle = TextBoxStyle()

    var textSize = CGSize(width: 240, height: 92) {
        didSet { layoutText() }
    }

    var textPosition: CGPoint? {
        didSet { layoutText() }
    }

    init() {
        super.init(frame: .zero)
        clipsToBounds = true
        canvas.backgroundColor = .systemBackground
        canvas.contentSize = pageSize
        canvas.minimumZoomScale = 0.5
        canvas.maximumZoomScale = 3
        addSubview(canvas)

        applyTextStyle(textStyle)
        textView.accessibilityLabel = "페이지 텍스트"
        textView.isHidden = true
        addSubview(textView)

        let indicator = UIImageView(image: UIImage(systemName: "arrow.up.left.and.arrow.down.right"))
        indicator.tintColor = .white
        indicator.contentMode = .center
        indicator.frame = CGRect(x: 7, y: 7, width: 26, height: 26)
        indicator.backgroundColor = .systemPurple
        indicator.layer.cornerRadius = 6
        resizeHandle.addSubview(indicator)
        resizeHandle.isHidden = true
        resizeHandle.addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(resizeTextBox)))
        addSubview(resizeHandle)

        var configuration = UIButton.Configuration.filled()
        configuration.image = UIImage(systemName: "slider.horizontal.3")
        configuration.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: 13)
        configuration.baseBackgroundColor = .systemPurple
        configuration.baseForegroundColor = .white
        configuration.contentInsets = .zero
        configuration.cornerStyle = .medium
        let formatIcon = UIButton(type: .system)
        formatIcon.configuration = configuration
        formatIcon.frame = CGRect(x: 7, y: 7, width: 26, height: 26)
        formatIcon.isUserInteractionEnabled = false
        formatIcon.isAccessibilityElement = false
        formatButton.addSubview(formatIcon)
        formatButton.accessibilityLabel = "텍스트 상자 서식"
        formatButton.isHidden = true
        formatButton.addTarget(self, action: #selector(openTextFormatting), for: .touchUpInside)
        addSubview(formatButton)

        registerForTraitChanges([UITraitUserInterfaceStyle.self]) { (view: InkCanvasSurface, _) in
            view.updateBorderColor()
        }
    }

    func applyTextStyle(_ style: TextBoxStyle) {
        textStyle = style
        textView.font = style.font
        textView.textColor = style.textColor?.uiColor ?? .label
        textView.backgroundColor = style.backgroundColor?.uiColor ?? .secondarySystemBackground
        textView.layer.cornerRadius = style.cornerRadius
        textView.layer.borderWidth = style.borderWidth
        updateBorderColor()
    }

    private func updateBorderColor() {
        let color = textStyle.borderColor?.uiColor ?? .separator
        textView.layer.borderColor = color.resolvedColor(with: traitCollection).cgColor
    }

    @objc private func openTextFormatting() {
        guard textPosition != nil else { return }
        textView.resignFirstResponder()
        onFormatText?()
    }

    @objc private func resizeTextBox(_ gesture: UIPanGestureRecognizer) {
        guard let textPosition else { return }
        switch gesture.state {
        case .began:
            textView.resignFirstResponder()
            resizeStart = textSize
        case .changed, .ended:
            let delta = gesture.translation(in: self)
            let zoom = canvas.zoomScale
            textSize = CGSize(
                width: min(max(resizeStart.width + delta.x / zoom, 96), pageSize.width - textPosition.x),
                height: min(max(resizeStart.height + delta.y / zoom, 54), pageSize.height - textPosition.y)
            )
        case .cancelled:
            textSize = resizeStart
        default:
            break
        }
    }

    required init?(coder: NSCoder) { nil }

    override func layoutSubviews() {
        super.layoutSubviews()
        canvas.frame = bounds
        layoutText()
    }

    func documentPosition(for point: CGPoint) -> CGPoint {
        let zoom = canvas.zoomScale
        return CGPoint(
            x: min(max((point.x + canvas.contentOffset.x) / zoom, 0), pageSize.width - textSize.width),
            y: min(max((point.y + canvas.contentOffset.y) / zoom, 0), pageSize.height - textSize.height)
        )
    }

    func layoutText() {
        guard let textPosition else {
            textView.isHidden = true
            resizeHandle.isHidden = true
            formatButton.isHidden = true
            return
        }
        let zoom = canvas.zoomScale
        let center = CGPoint(
            x: (textPosition.x + textSize.width / 2) * zoom - canvas.contentOffset.x,
            y: (textPosition.y + textSize.height / 2) * zoom - canvas.contentOffset.y
        )
        let transform = CGAffineTransform(scaleX: zoom, y: zoom)
        guard textView.isHidden || textView.bounds.size != textSize
                || textView.transform != transform || textView.center != center else { return }

        if textView.bounds.size != textSize { textView.bounds.size = textSize }
        if textView.transform != transform { textView.transform = transform }
        textView.center = center
        textView.isHidden = false

        let corner = CGPoint(
            x: center.x + textSize.width * zoom / 2,
            y: center.y + textSize.height * zoom / 2
        )
        resizeHandle.frame = CGRect(x: corner.x - 40, y: corner.y - 40, width: 40, height: 40)
        formatButton.frame = resizeHandle.frame.offsetBy(dx: -resizeHandle.frame.width, dy: 0)
        resizeHandle.isHidden = false
        formatButton.isHidden = false
    }
}

private enum InkPage {
    private struct SavedPage: Codable {
        let text: String
        let drawingData: Data
        let textPosition: CGPoint?
        let textSize: CGSize?
        let textStyle: TextBoxStyle?
    }

    static func load() throws -> (
        drawing: PKDrawing, text: String, textPosition: CGPoint?, textSize: CGSize?, textStyle: TextBoxStyle?
    ) {
        let directory = try storageDirectory()
        let pageURL = directory.appendingPathComponent("prototype-page.json")
        if let data = try readIfPresent(pageURL) {
            let page = try JSONDecoder().decode(SavedPage.self, from: data)
            let position = page.textPosition ?? (page.text.isEmpty ? nil : CGPoint(x: 24, y: 24))
            return (try PKDrawing(data: page.drawingData), page.text, position, page.textSize, page.textStyle)
        }

        let legacyURL = directory.appendingPathComponent("prototype-page.ink")
        if let data = try readIfPresent(legacyURL) {
            return (try PKDrawing(data: data), "", nil, nil, nil)
        }
        return (PKDrawing(), "", nil, nil, nil)
    }

    static func save(
        drawing: PKDrawing, text: String, textPosition: CGPoint?, textSize: CGSize, textStyle: TextBoxStyle
    ) throws {
        let directory = try storageDirectory()
        let page = SavedPage(
            text: text, drawingData: drawing.dataRepresentation(), textPosition: textPosition,
            textSize: textSize, textStyle: textStyle
        )
        let data = try JSONEncoder().encode(page)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try data.write(to: directory.appendingPathComponent("prototype-page.json"), options: .atomic)
    }

    private static func readIfPresent(_ url: URL) throws -> Data? {
        do {
            return try Data(contentsOf: url)
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
            return nil
        }
    }

    private static func storageDirectory() throws -> URL {
        try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: false
        ).appendingPathComponent("MeMento", isDirectory: true)
    }
}
