import SwiftUI

struct TasksView: View {
    @EnvironmentObject var store: DataStore
    @State private var showAdd  = false
    @State private var filterComplete: Bool? = nil
    @State private var filterCat: TaskCategory? = nil
    @State private var editTask: FarmTask? = nil

    var filtered: [FarmTask] {
        store.tasks
            .filter { t in
                (filterComplete == nil || t.isCompleted == filterComplete) &&
                (filterCat == nil || t.category == filterCat)
            }
            .sorted {
                if $0.isCompleted != $1.isCompleted { return !$0.isCompleted }
                return $0.dueDate < $1.dueDate
            }
    }

    var completedCount: Int { store.tasks.filter { $0.isCompleted }.count }
    var pendingCount:   Int { store.tasks.filter { !$0.isCompleted }.count }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Summary
                HStack(spacing: 0) {
                    TaskSummaryPill(label: "Pending", count: pendingCount, color: Color.nfWarning)
                    Divider().frame(height: 36).background(Color.nfDivider)
                    TaskSummaryPill(label: "Done", count: completedCount, color: Color.nfGreen)
                    Divider().frame(height: 36).background(Color.nfDivider)
                    TaskSummaryPill(label: "Total", count: store.tasks.count, color: Color.nfBrownLight)
                }
                .background(Color.nfBgSoft)

                // Filters
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "All",     isActive: filterComplete == nil) { filterComplete = nil }
                        FilterChip(title: "Pending", isActive: filterComplete == false, color: Color.nfWarning) { filterComplete = false }
                        FilterChip(title: "Done",    isActive: filterComplete == true,  color: Color.nfGreen)   { filterComplete = true  }
                        Divider().frame(height: 20).background(Color.nfDivider)
                        ForEach(TaskCategory.allCases) { cat in
                            FilterChip(title: cat.emoji + " " + cat.rawValue, isActive: filterCat == cat) {
                                filterCat = filterCat == cat ? nil : cat
                            }
                        }
                    }
                    .padding(.horizontal, 16).padding(.vertical, 8)
                }

                if filtered.isEmpty {
                    Spacer()
                    NFEmptyState(icon: "checkmark.circle.fill", title: "No Tasks", subtitle: "Add tasks to stay organized")
                    Spacer()
                } else {
                    List {
                        ForEach(filtered) { task in
                            TaskRow(task: task)
                                .listRowBackground(Color.nfBg)
                                .listRowSeparator(.hidden)
                                .contextMenu {
                                    Button(action: { editTask = task }) { Label("Edit", systemImage: "pencil") }
                                    if task.isCompleted {
                                        Button(action: { store.uncompleteTask(task) }) { Label("Mark Pending", systemImage: "arrow.counterclockwise") }
                                    } else {
                                        Button(action: { store.completeTask(task) }) { Label("Mark Done", systemImage: "checkmark.circle") }
                                    }
                                    Button(role: .destructive, action: { store.deleteTask(task) }) {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                        .onDelete { idxSet in
                            idxSet.forEach { i in store.deleteTask(filtered[i]) }
                        }
                    }
                    .listStyle(.plain)
                    .background(Color.nfBg)
                }
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle("Tasks")
            .navigationBarTitleDisplayMode(.large)
            .navigationBarItems(trailing: Button(action: { showAdd = true }) {
                Image(systemName: "plus.circle.fill").foregroundColor(Color.nfBrown).font(.system(size: 22))
            })
            .sheet(isPresented: $showAdd) { AddTaskView() }
            .sheet(item: $editTask) { AddTaskView(editing: $0) }
        }
    }
}

struct TaskSummaryPill: View {
    let label: String
    let count: Int
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Text("\(count)").font(.nfTitle3()).foregroundColor(color)
            Text(label).font(.nfSmall()).foregroundColor(Color.nfTextDim)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

struct TaskRow: View {
    @EnvironmentObject var store: DataStore
    let task: FarmTask

    var isOverdue: Bool { !task.isCompleted && task.dueDate < Date() }

    var body: some View {
        HStack(spacing: 12) {
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    if task.isCompleted { store.uncompleteTask(task) }
                    else { store.completeTask(task) }
                }
            }) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundColor(task.isCompleted ? Color.nfGreen : Color.nfDividerStr)
                    .scaleEffect(task.isCompleted ? 1.1 : 1.0)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(task.title)
                    .font(.nfBody())
                    .foregroundColor(task.isCompleted ? Color.nfTextDim : Color.nfText)
                    .strikethrough(task.isCompleted, color: Color.nfTextDim)
                HStack(spacing: 6) {
                    Text(task.category.emoji + " " + task.category.rawValue)
                        .font(.nfSmall()).foregroundColor(Color.nfTextDim)
                    Text("•").font(.nfSmall()).foregroundColor(Color.nfTextDim)
                    Text(task.dueDate.formatted(date: .abbreviated, time: .omitted))
                        .font(.nfSmall())
                        .foregroundColor(isOverdue ? Color.nfDanger : Color.nfTextDim)
                }
            }

            Spacer()
            NFStatusBadge(text: task.priority.rawValue, color: Color(hex: task.priority.colorHex))
        }
        .padding(12)
        .nfCard()
        .padding(.vertical, 2)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isOverdue ? Color.nfDanger.opacity(0.4) : Color.clear, lineWidth: 1.5)
        )
    }
}

struct AddTaskView: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.presentationMode) var dismiss

    var editing: FarmTask? = nil

    @State private var title     = ""
    @State private var category  = TaskCategory.other
    @State private var priority  = TaskPriority.medium
    @State private var dueDate   = Date()
    @State private var notes     = ""
    @State private var groupId: UUID? = nil
    @State private var showError = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    ZStack {
                        Circle().fill(Color.nfYellow.opacity(0.15)).frame(width: 80, height: 80)
                        Image(systemName: "checkmark.circle.fill").font(.system(size: 36)).foregroundColor(Color.nfYellow)
                    }
                    .padding(.top, 8)

                    VStack(spacing: 14) {
                        NFTextField(placeholder: "Task Title *", text: $title, icon: "text.badge.checkmark")

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Category").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()),
                                                GridItem(.flexible())], spacing: 8) {
                                ForEach(TaskCategory.allCases) { cat in
                                    Button(action: { category = cat }) {
                                        VStack(spacing: 3) {
                                            Text(cat.emoji).font(.system(size: 18))
                                            Text(cat.rawValue).font(.nfSmall()).foregroundColor(Color.nfText).lineLimit(1)
                                        }
                                        .frame(maxWidth: .infinity).padding(.vertical, 8)
                                        .background(category == cat ? Color.nfYellow : Color.nfBgSoft)
                                        .cornerRadius(10)
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Priority").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            HStack(spacing: 8) {
                                ForEach(TaskPriority.allCases) { p in
                                    Button(action: { priority = p }) {
                                        Text(p.rawValue)
                                            .font(.nfCaption())
                                            .foregroundColor(priority == p ? Color(hex: p.colorHex) : Color.nfTextDim)
                                            .padding(.horizontal, 14).padding(.vertical, 8)
                                            .background(priority == p ? Color(hex: p.colorHex).opacity(0.2) : Color.nfBgSoft)
                                            .cornerRadius(20)
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Due Date").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            DatePicker("", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                                .labelsHidden().datePickerStyle(.compact)
                                .padding(10).background(Color.nfBgLight).cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.nfDivider, lineWidth: 1.5))
                        }

                        if !store.birdGroups.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Related Group (optional)").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        Button(action: { groupId = nil }) {
                                            Text("None").font(.nfCaption())
                                                .foregroundColor(groupId == nil ? Color.nfBrownDark : Color.nfTextDim)
                                                .padding(.horizontal, 12).padding(.vertical, 7)
                                                .background(groupId == nil ? Color.nfYellow : Color.nfBgSoft)
                                                .cornerRadius(20)
                                        }
                                        ForEach(store.birdGroups) { g in
                                            Button(action: { groupId = g.id }) {
                                                Text(g.birdType.emoji + " " + g.name).font(.nfCaption())
                                                    .foregroundColor(groupId == g.id ? Color.nfBrownDark : Color.nfTextDim)
                                                    .padding(.horizontal, 12).padding(.vertical, 7)
                                                    .background(groupId == g.id ? Color.nfYellow : Color.nfBgSoft)
                                                    .cornerRadius(20)
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        NFTextField(placeholder: "Notes (optional)", text: $notes, icon: "note.text")
                    }
                    .padding(.horizontal, 20)

                    if showError {
                        Text("Please enter task title").font(.nfCaption()).foregroundColor(Color.nfDanger).padding(.horizontal, 20)
                    }

                    NFPrimaryButton(editing != nil ? "Update Task" : "Save Task", icon: "checkmark") {
                        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { showError = true; return }
                        if var t = editing {
                            t.title = title; t.category = category; t.priority = priority
                            t.dueDate = dueDate; t.notes = notes; t.groupId = groupId
                            store.updateTask(t)
                        } else {
                            store.addTask(FarmTask(title: title, category: category, priority: priority,
                                                   dueDate: dueDate, notes: notes, groupId: groupId))
                        }
                        dismiss.wrappedValue.dismiss()
                    }
                    .padding(.horizontal, 20).padding(.bottom, 20)
                }
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle(editing != nil ? "Edit Task" : "Add Task")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: Button("Cancel") { dismiss.wrappedValue.dismiss() }.foregroundColor(Color.nfBrown))
        }
        .onAppear {
            if let t = editing {
                title = t.title; category = t.category; priority = t.priority
                dueDate = t.dueDate; notes = t.notes; groupId = t.groupId
            }
        }
    }
}
