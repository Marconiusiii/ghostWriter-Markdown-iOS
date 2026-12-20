import SwiftUI
import UIKit

enum EditorFileCommand {
    case rename, reference, find, jump, language, baseStyle, save, inclusion, duplicate
    case share
}

struct EditorFileActionsView: UIViewRepresentable {
    let isHelpManual: Bool
    let saving: Bool
    let inclusionLabel: String?
    let onOpen: () -> Void
    let onSelect: (EditorFileCommand) -> Void

    let onMenuReturn: () -> Void

    // Only a dismissal that stays in the editor should return to this button.
    // Commands opening another screen leave focus to that presentation.
    @MainActor
    final class Coordinator {
        var returnsToButton = false
        var view: EditorFileActionsView

        init(_ view: EditorFileActionsView) {
            self.view = view
        }

        func action(_ title: String, _ command: EditorFileCommand) -> UIAction {
            UIAction(title: title) { [weak self] _ in
                guard let self else { return }
                switch command {
                case .save, .inclusion: returnsToButton = true
                default: returnsToButton = false
                }
                view.onSelect(command)
            }
        }
    }

    private final class MenuButton: UIButton {
        var onMenuEnd: (() -> Void)?

        override func contextMenuInteraction(
            _ interaction: UIContextMenuInteraction,
            willEndFor configuration: UIContextMenuConfiguration,
            animator: UIContextMenuInteractionAnimating?
        ) {
            super.contextMenuInteraction(interaction, willEndFor: configuration, animator: animator)
            if let animator {
                animator.addCompletion { [weak self] in self?.onMenuEnd?() }
            } else {
                onMenuEnd?()
            }
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UIButton {
        var appearance = UIButton.Configuration.filled()
        appearance.baseBackgroundColor = UIColor(resource: .accentSoft)
        appearance.baseForegroundColor = UIColor(resource: .ghostAccent)
        appearance.cornerStyle = .capsule
        appearance.background.strokeColor = UIColor(resource: .ghostBorder)
        appearance.background.strokeWidth = 1
        appearance.background.backgroundInsets = NSDirectionalEdgeInsets(top: 2, leading: 2, bottom: 2, trailing: 14)
        appearance.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 12)
        appearance.preferredSymbolConfigurationForImage = Self.symbolConfiguration(for: context.environment.dynamicTypeSize)
        appearance.image = UIImage(systemName: "ellipsis.circle")
        let button = MenuButton(configuration: appearance)
#if DEBUG
		LibraryReturnTrace.fileActions = button
		LibraryReturnTrace.editorEvent("File Actions created")
#endif
        button.onMenuEnd = { [weak coordinator = context.coordinator] in
#if DEBUG
			LibraryReturnTrace.editorEvent("File Actions menu ended")
#endif
            guard let coordinator, coordinator.returnsToButton else { return }
            coordinator.returnsToButton = false
#if DEBUG
			LibraryReturnTrace.editorEvent("File Actions menu return callback")
#endif
            coordinator.view.onMenuReturn()
        }
        button.accessibilityLabel = String(localized: "File Actions")
        button.showsMenuAsPrimaryAction = true
        button.addAction(UIAction { [weak coordinator = context.coordinator] _ in
            coordinator?.returnsToButton = true
#if DEBUG
			LibraryReturnTrace.editorEvent("File Actions menu triggered")
#endif
            coordinator?.view.onOpen()
        }, for: .menuActionTriggered)
        button.menu = makeMenu(context.coordinator)
        return button
    }

    // The native menu button fills the column offered by the editor toolbar.
    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UIButton, context: Context) -> CGSize? {
        let size = proposal.replacingUnspecifiedDimensions(by: CGSize(width: 56, height: 44))
        guard size.width.isFinite, size.height.isFinite else { return nil }
        return CGSize(width: max(56, size.width), height: max(44, size.height))
    }

    private static func symbolConfiguration(for size: DynamicTypeSize) -> UIImage.SymbolConfiguration {
        // Leave room for the stroke in the toolbar button at its minimum height.
        UIImage.SymbolConfiguration(pointSize: size.isAccessibilitySize ? 30 : 22, weight: .medium)
    }

    func updateUIView(_ button: UIButton, context: Context) {
        let symbol = Self.symbolConfiguration(for: context.environment.dynamicTypeSize)
        if button.configuration?.preferredSymbolConfigurationForImage != symbol {
            button.configuration?.preferredSymbolConfigurationForImage = symbol
        }
        let previous = context.coordinator.view
        context.coordinator.view = self
        if previous.isHelpManual != isHelpManual || previous.saving != saving ||
            previous.inclusionLabel != inclusionLabel {
            button.menu = makeMenu(context.coordinator)
#if DEBUG
			LibraryReturnTrace.editorEvent("File Actions menu rebuilt")
#endif
        }
    }

    private func makeMenu(_ coordinator: Coordinator) -> UIMenu {
        var commands: [UIMenuElement] = []
        if !isHelpManual {
            commands.append(coordinator.action(String(localized: "Rename Document"), .rename))
        }
        commands.append(coordinator.action(String(localized: "Markdown Reference"), .reference))
        commands.append(coordinator.action(String(localized: "Find and Replace"), .find))
        commands.append(coordinator.action(String(localized: "Jump to Line…"), .jump))
        if !isHelpManual {
            commands.append(coordinator.action(String(localized: "Document Language…"), .language))
            commands.append(coordinator.action(String(localized: "Base Style…"), .baseStyle))
        }
        let save = coordinator.action(String(localized: "Save Now"), .save)
        if saving { save.attributes = .disabled }
        commands.append(save)
        if !isHelpManual, let inclusionLabel {
            commands.append(coordinator.action(inclusionLabel, .inclusion))
        }
        commands.append(coordinator.action(String(localized: "Share…"), .share))
        if !isHelpManual {
            commands.append(coordinator.action(String(localized: "Duplicate"), .duplicate))
        }
        return UIMenu(children: commands)
    }
}

enum EditorFileShortcutRequest: Equatable {
    case idle, save, find, jump

    var command: EditorFileCommand? {
        switch self {
        case .idle: nil
        case .save: .save
        case .find: .find
        case .jump: .jump
        }
    }
}

private struct EditorFileShortcutsKey: FocusedValueKey {
    typealias Value = Binding<EditorFileShortcutRequest>
}

extension FocusedValues {
    var editorFileShortcuts: Binding<EditorFileShortcutRequest>? {
        get { self[EditorFileShortcutsKey.self] }
        set { self[EditorFileShortcutsKey.self] = newValue }
    }
}

struct EditorFileCommands: Commands {
    @FocusedBinding(\.editorFileShortcuts) private var shortcutRequest

    var body: some Commands {
        CommandGroup(after: .newItem) {
            Button("Save Now") { shortcutRequest = .save }
                .keyboardShortcut("s", modifiers: .command)
                .disabled(shortcutRequest == nil)
        }
        CommandGroup(after: .textEditing) {
            Button("Find and Replace") { shortcutRequest = .find }
                .keyboardShortcut("f", modifiers: [.command, .shift])
                .disabled(shortcutRequest == nil)
            Button("Jump to Line…") { shortcutRequest = .jump }
                .keyboardShortcut("j", modifiers: [.command, .shift])
                .disabled(shortcutRequest == nil)
        }
    }
}
