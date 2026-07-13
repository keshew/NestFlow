import SwiftUI

struct NotesView: View {
    @EnvironmentObject var store: DataStore
    @State private var showAdd  = false
    @State private var editNote: FarmNote? = nil
    @State private var searchText = ""

    var filtered: [FarmNote] {
        guard !searchText.isEmpty else { return store.notes.sorted { $0.createdAt > $1.createdAt } }
        return store.notes.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.content.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass").foregroundColor(Color.nfTextDim)
                    TextField("Search notes…", text: $searchText)
                        .font(.nfBody()).foregroundColor(Color.nfText)
                    if !searchText.isEmpty {
                        Button(action: { searchText = "" }) {
                            Image(systemName: "xmark.circle.fill").foregroundColor(Color.nfTextDim)
                        }
                    }
                }
                .padding(11).background(Color.nfBgSoft).cornerRadius(12)
                .padding(.horizontal, 16).padding(.top, 10).padding(.bottom, 4)

                if filtered.isEmpty {
                    Spacer()
                    NFEmptyState(icon: "note.text.badge.plus", title: "No Notes",
                                 subtitle: searchText.isEmpty ? "Add your first note or photo" : "No matching notes")
                    Spacer()
                } else {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            ForEach(filtered) { note in
                                NoteCard(note: note,
                                         groupName: note.groupId.flatMap { id in store.birdGroups.first { $0.id == id }?.name })
                                    .onTapGesture { editNote = note }
                                    .contextMenu {
                                        Button(action: { editNote = note }) { Label("Edit", systemImage: "pencil") }
                                        Button(role: .destructive, action: { store.deleteNote(note) }) {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                            }
                        }
                        .padding(16)
                    }
                }
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle("Notes & Photos")
            .navigationBarTitleDisplayMode(.large)
            .navigationBarItems(trailing: Button(action: { showAdd = true }) {
                Image(systemName: "plus.circle.fill").foregroundColor(Color.nfBrown).font(.system(size: 22))
            })
            .sheet(isPresented: $showAdd) { AddNoteView() }
            .sheet(item: $editNote) { AddNoteView(editing: $0) }
        }
    }
}

struct NoteCard: View {
    let note: FarmNote
    let groupName: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let data = note.photoData, let img = UIImage(data: data) {
                Image(uiImage: img)
                    .resizable().scaledToFill()
                    .frame(height: 90).clipped().cornerRadius(10)
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.nfYellow.opacity(0.2))
                        .frame(height: 60)
                    Image(systemName: "note.text")
                        .font(.system(size: 24)).foregroundColor(Color.nfYellow)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(note.title).font(.nfCaption()).foregroundColor(Color.nfText).lineLimit(2)
                if !note.content.isEmpty {
                    Text(note.content).font(.nfSmall()).foregroundColor(Color.nfTextDim).lineLimit(2)
                }
                HStack {
                    if let gn = groupName {
                        Text(gn).font(.nfSmall()).foregroundColor(Color.nfBrownLight)
                    }
                    Spacer()
                    Text(note.date.formatted(date: .abbreviated, time: .omitted))
                        .font(.nfSmall()).foregroundColor(Color.nfTextDim)
                }
            }
        }
        .padding(10)
        .nfCard()
    }
}

struct AddNoteView: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.presentationMode) var dismiss

    var editing: FarmNote? = nil

    @State private var title    = ""
    @State private var content  = ""
    @State private var groupId: UUID? = nil
    @State private var date     = Date()
    @State private var showImagePicker = false
    @State private var photoData: Data? = nil
    @State private var showError = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Photo area
                    Button(action: { showImagePicker = true }) {
                        if let data = photoData, let img = UIImage(data: data) {
                            Image(uiImage: img)
                                .resizable().scaledToFill()
                                .frame(maxWidth: .infinity, maxHeight: 180).clipped()
                                .cornerRadius(16)
                        } else {
                            ZStack {
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.nfBgSoft).frame(height: 100)
                                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.nfDivider.opacity(0.6), style: StrokeStyle(lineWidth: 1.5, dash: [6])))
                                VStack(spacing: 6) {
                                    Image(systemName: "camera.fill").font(.system(size: 24)).foregroundColor(Color.nfYellow)
                                    Text("Tap to add photo").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20).padding(.top, 8)

                    VStack(spacing: 14) {
                        NFTextField(placeholder: "Note Title *", text: $title, icon: "note.text")

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Content").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            ZStack(alignment: .topLeading) {
                                if content.isEmpty {
                                    Text("Write your note here…").font(.nfBody()).foregroundColor(Color.nfTextDim)
                                        .padding(.horizontal, 16).padding(.vertical, 14)
                                }
                                TextEditor(text: $content)
                                    .font(.nfBody()).foregroundColor(Color.nfText)
                                    .frame(minHeight: 120)
                                    .padding(.horizontal, 10).padding(.vertical, 8)
                            }
                            .background(Color.nfBgLight).cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.nfDivider, lineWidth: 1.5))
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Date").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            DatePicker("", selection: $date, displayedComponents: .date)
                                .labelsHidden().datePickerStyle(.compact)
                                .padding(10).background(Color.nfBgLight).cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.nfDivider, lineWidth: 1.5))
                        }

                        if !store.birdGroups.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Attach to Group (optional)").font(.nfCaption()).foregroundColor(Color.nfTextDim)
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
                    }
                    .padding(.horizontal, 20)

                    if showError {
                        Text("Enter note title").font(.nfCaption()).foregroundColor(Color.nfDanger).padding(.horizontal, 20)
                    }

                    VStack(spacing: 12) {
                        NFPrimaryButton(editing != nil ? "Update Note" : "Save Note", icon: "checkmark") {
                            guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { showError = true; return }
                            if var n = editing {
                                n.title = title; n.content = content; n.groupId = groupId
                                n.date = date; n.photoData = photoData
                                store.updateNote(n)
                            } else {
                                store.addNote(FarmNote(title: title, content: content, photoData: photoData,
                                                       groupId: groupId, date: date))
                            }
                            dismiss.wrappedValue.dismiss()
                        }
                        if photoData != nil {
                            Button(action: { photoData = nil }) {
                                Text("Remove Photo").font(.nfCaption()).foregroundColor(Color.nfDanger)
                            }
                        }
                    }
                    .padding(.horizontal, 20).padding(.bottom, 20)
                }
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle(editing != nil ? "Edit Note" : "Add Note")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: Button("Cancel") { dismiss.wrappedValue.dismiss() }.foregroundColor(Color.nfBrown))
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePickerView(imageData: $photoData)
        }
        .onAppear {
            if let n = editing {
                title = n.title; content = n.content; groupId = n.groupId
                date = n.date; photoData = n.photoData
            }
        }
    }
}

struct ImagePickerView: UIViewControllerRepresentable {
    @Binding var imageData: Data?
    @Environment(\.presentationMode) var dismiss

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePickerView
        init(_ parent: ImagePickerView) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let img = info[.originalImage] as? UIImage {
                parent.imageData = img.jpegData(compressionQuality: 0.6)
            }
            parent.dismiss.wrappedValue.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss.wrappedValue.dismiss()
        }
    }
}
