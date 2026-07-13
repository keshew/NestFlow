import SwiftUI

struct CalendarView: View {
    @EnvironmentObject var store: DataStore
    @State private var selectedDate = Date()
    @State private var showAdd      = false
    @State private var month        = Date()

    private let cal = Calendar.current

    var daysInMonth: [Date?] {
        guard let range = cal.range(of: .day, in: .month, for: month),
              let first = cal.date(from: cal.dateComponents([.year, .month], from: month)) else { return [] }
        let weekday = cal.component(.weekday, from: first) - 1
        var result: [Date?] = Array(repeating: nil, count: weekday)
        for day in range {
            result.append(cal.date(byAdding: .day, value: day - 1, to: first))
        }
        return result
    }

    var selectedEvents: [CalendarEvent] { store.events(for: selectedDate) }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Month navigation
                HStack {
                    Button(action: { month = cal.date(byAdding: .month, value: -1, to: month)! }) {
                        Image(systemName: "chevron.left").foregroundColor(Color.nfBrown).font(.system(size: 16, weight: .semibold))
                    }
                    Spacer()
                    Text(month.formatted(.dateTime.month(.wide).year()))
                        .font(.nfTitle3()).foregroundColor(Color.nfText)
                    Spacer()
                    Button(action: { month = cal.date(byAdding: .month, value: 1, to: month)! }) {
                        Image(systemName: "chevron.right").foregroundColor(Color.nfBrown).font(.system(size: 16, weight: .semibold))
                    }
                }
                .padding(.horizontal, 20).padding(.vertical, 12)

                // Day labels
                HStack {
                    ForEach(["S","M","T","W","T","F","S"], id: \.self) { d in
                        Text(d).font(.nfSmall()).foregroundColor(Color.nfTextDim).frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 8)

                // Calendar grid
                let cols = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
                LazyVGrid(columns: cols, spacing: 4) {
                    ForEach(daysInMonth.indices, id: \.self) { i in
                        if let d = daysInMonth[i] {
                            let isSelected = cal.isDate(d, inSameDayAs: selectedDate)
                            let isToday    = cal.isDateInToday(d)
                            let hasEvents  = !store.events(for: d).isEmpty
                            Button(action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { selectedDate = d }
                            }) {
                                ZStack {
                                    Circle()
                                        .fill(isSelected ? Color.nfYellow : (isToday ? Color.nfYellow.opacity(0.2) : Color.clear))
                                        .frame(width: 36, height: 36)
                                    Text("\(cal.component(.day, from: d))")
                                        .font(.nfBody())
                                        .foregroundColor(isSelected ? Color.nfBrownDark : (isToday ? Color.nfYellowAct : Color.nfText))
                                    if hasEvents && !isSelected {
                                        VStack {
                                            Spacer()
                                            Circle().fill(Color.nfGreen).frame(width: 5, height: 5)
                                        }
                                        .frame(height: 36)
                                    }
                                }
                            }
                            .frame(height: 42)
                        } else {
                            Color.clear.frame(height: 42)
                        }
                    }
                }
                .padding(.horizontal, 8).padding(.bottom, 8)

                Divider().background(Color.nfDivider)

                // Events for selected day
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(selectedDate.formatted(.dateTime.weekday(.wide).month().day()))
                            .font(.nfTitle3()).foregroundColor(Color.nfText)
                        Spacer()
                        Button(action: { month = Date(); selectedDate = Date() }) {
                            Text("Today").font(.nfCaption()).foregroundColor(Color.nfBrown)
                        }
                    }
                    .padding(.horizontal, 16).padding(.top, 8)

                    if selectedEvents.isEmpty {
                        VStack {
                            Spacer()
                            NFEmptyState(icon: "calendar.badge.plus", title: "No Events", subtitle: "Tap + to add an event for this day")
                            Spacer()
                        }
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 8) {
                                ForEach(selectedEvents) { event in
                                    CalendarEventRow(event: event)
                                        .swipeActions(edge: .trailing) {
                                            Button(role: .destructive) { store.deleteEvent(event) } label: {
                                                Label("Delete", systemImage: "trash")
                                            }
                                        }
                                }
                            }
                            .padding(.horizontal, 16).padding(.bottom, 16)
                        }
                    }
                }
                .frame(maxHeight: .infinity)
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle("Calendar")
            .navigationBarTitleDisplayMode(.large)
            .navigationBarItems(trailing: Button(action: { showAdd = true }) {
                Image(systemName: "plus.circle.fill").foregroundColor(Color.nfBrown).font(.system(size: 22))
            })
            .sheet(isPresented: $showAdd) { AddEventView(defaultDate: selectedDate) }
        }
    }
}

struct CalendarEventRow: View {
    @EnvironmentObject var store: DataStore
    let event: CalendarEvent

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(hex: event.type.colorHex))
                .frame(width: 4, height: 44)
            Text(event.type.emoji).font(.system(size: 22))
            VStack(alignment: .leading, spacing: 2) {
                Text(event.title).font(.nfHeadline()).foregroundColor(Color.nfText)
                    .strikethrough(event.isCompleted, color: Color.nfTextDim)
                HStack(spacing: 6) {
                    Text(event.type.rawValue).font(.nfSmall()).foregroundColor(Color.nfTextDim)
                    if let end = event.endDate {
                        Text("• " + end.formatted(date: .omitted, time: .shortened))
                            .font(.nfSmall()).foregroundColor(Color.nfTextDim)
                    }
                }
            }
            Spacer()
            Button(action: {
                var updated = event; updated.isCompleted.toggle()
                store.updateEvent(updated)
            }) {
                Image(systemName: event.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundColor(event.isCompleted ? Color.nfGreen : Color.nfDividerStr)
            }
        }
        .padding(12)
        .nfCard()
    }
}

struct AddEventView: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.presentationMode) var dismiss

    var defaultDate: Date = Date()

    @State private var title     = ""
    @State private var type      = CalendarEventType.other
    @State private var date      = Date()
    @State private var hasEnd    = false
    @State private var endDate   = Date().addingTimeInterval(3600)
    @State private var notes     = ""
    @State private var groupId: UUID? = nil
    @State private var showError = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    ZStack {
                        Circle().fill(Color.nfYellow.opacity(0.15)).frame(width: 80, height: 80)
                        Image(systemName: "calendar.badge.plus").font(.system(size: 34)).foregroundColor(Color.nfYellow)
                    }
                    .padding(.top, 8)

                    VStack(spacing: 14) {
                        NFTextField(placeholder: "Event Title *", text: $title, icon: "calendar")

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Event Type").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(CalendarEventType.allCases) { t in
                                        Button(action: { type = t }) {
                                            HStack(spacing: 4) {
                                                Text(t.emoji)
                                                Text(t.rawValue).font(.nfCaption())
                                                    .foregroundColor(type == t ? Color.nfBrownDark : Color.nfTextDim)
                                            }
                                            .padding(.horizontal, 12).padding(.vertical, 7)
                                            .background(type == t ? Color(hex: t.colorHex).opacity(0.25) : Color.nfBgSoft)
                                            .cornerRadius(20)
                                        }
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Date & Time").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            DatePicker("", selection: $date, displayedComponents: [.date, .hourAndMinute])
                                .labelsHidden().datePickerStyle(.compact)
                                .padding(10).background(Color.nfBgLight).cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.nfDivider, lineWidth: 1.5))
                        }

                        Toggle(isOn: $hasEnd) {
                            Text("Set End Time").font(.nfBody()).foregroundColor(Color.nfText)
                        }
                        .tint(Color.nfYellow).padding(.horizontal, 4)

                        if hasEnd {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("End Time").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                                DatePicker("", selection: $endDate, in: date..., displayedComponents: [.date, .hourAndMinute])
                                    .labelsHidden().datePickerStyle(.compact)
                                    .padding(10).background(Color.nfBgLight).cornerRadius(12)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.nfDivider, lineWidth: 1.5))
                            }
                        }

                        NFTextField(placeholder: "Notes (optional)", text: $notes, icon: "note.text")
                    }
                    .padding(.horizontal, 20)

                    if showError {
                        Text("Enter event title").font(.nfCaption()).foregroundColor(Color.nfDanger).padding(.horizontal, 20)
                    }

                    NFPrimaryButton("Save Event", icon: "checkmark") {
                        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { showError = true; return }
                        let event = CalendarEvent(title: title, type: type, date: date,
                                                  endDate: hasEnd ? endDate : nil, notes: notes)
                        store.addEvent(event)
                        dismiss.wrappedValue.dismiss()
                    }
                    .padding(.horizontal, 20).padding(.bottom, 20)
                }
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle("Add Event")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: Button("Cancel") { dismiss.wrappedValue.dismiss() }.foregroundColor(Color.nfBrown))
        }
        .onAppear { date = defaultDate }
    }
}
