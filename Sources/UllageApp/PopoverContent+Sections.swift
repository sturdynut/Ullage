#if os(macOS)
import SwiftUI
import UllageCore

extension PopoverContent {
    /// Each section is its name and one line of figures, expanding in place
    /// to the full detail; its ↗, and Open Ullage below, open the main window.
    @ViewBuilder
    var sections: some View {
        VStack(alignment: .leading, spacing: 10) {
            if model.isRestarting {
                Text("Restarting…").font(.caption).foregroundStyle(.secondary)
            } else if !model.isWatching {
                Text("Monitoring stopped").font(.caption).foregroundStyle(.orange)
            }
            if let composition = model.composition {
                PopoverSection("Context", scope: scopeName,
                               shares: composition.segments.map {
                                   RuleShare(color: CompositionView.color(for: $0.name), weight: Double($0.tokens))
                               },
                               isExpanded: $compositionExpanded,
                               open: { open(.composition) }, summary: {
                    ReadoutLine(items: zip(composition.summary, composition.segments).map {
                        ReadoutLine.Item(readout: $0, dot: CompositionView.color(for: $1.name))
                    })
                }, detail: {
                    CompositionView(composition: composition, expanded: true, showsTitle: false,
                                    onOpen: { open(.composition) })
                })
            }
            if model.state.status != .empty {
                PopoverSection("Session information", scope: scopeName, isExpanded: $detailsExpanded,
                               open: { open(.session) }, summary: {
                    statsSummary
                }, detail: {
                    stats
                })
            }
            if let tree = model.agents, !tree.isEmpty {
                // A selected agent keeps the tree open: collapsing it would
                // hide the only control that says which window you are in.
                PopoverSection("Agents",
                               isExpanded: Binding(get: { agentsExpanded || model.focusedAgent != nil },
                                                   set: { agentsExpanded = $0 }),
                               open: { open(.agents) }, trailing: { agentsTrailing }, summary: {
                    ReadoutLine(tree.summary)
                }, detail: {
                    AgentTreeView(
                        tree: tree,
                        mainThreadDetail: mainThreadDetail,
                        mainThreadOccupancy: model.state.occupancy,
                        focus: model.focus,
                        onSelect: { model.focus(on: $0) }
                    )
                })
            }
            if !model.savers.isEmpty {
                PopoverSection("Context tools", isExpanded: $saversExpanded, open: { open(.savers) }, summary: {
                    ReadoutLine(model.savers.summary)
                }, detail: {
                    SaversView(panel: model.savers, expanded: true,
                               onSwitch: { model.setSaver($0, on: $1) },
                               onUndo: { model.undoSaver($0) },
                               onPlan: { saver, action in
                                   let plan = model.installPlan(saver, action)
                                   if InstallConfirmation.confirm(plan) { model.run(plan) }
                               })
                })
            }
            // Last: the account's allowance, not this session's window — the
            // sections above all describe the session.
            planLimitsSection
            if let errorMessage = model.errorMessage {
                Text(errorMessage)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .lineLimit(3)
            }
            actions
                .padding(.top, 2)
        }
    }

    var stats: some View {
        Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 3) {
            ForEach(SessionInfo.rows(figures, history: model.history), id: \.label) { item in
                GridRow {
                    Text(item.label).foregroundStyle(.secondary)
                    Text(item.value)
                        .monospacedDigit()
                        .textSelection(.enabled)
                        .gridColumnAlignment(.trailing)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
        }
        .font(.callout)
    }

}
#endif
