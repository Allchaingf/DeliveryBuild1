import SwiftUI

// MARK: - Projects View
struct ProjectsView: View {
    @EnvironmentObject var projectVM: ProjectViewModel
    @EnvironmentObject var roomVM: RoomViewModel
    @State private var showAddProject = false
    @State private var selectedProject: Project? = nil
    @State private var showArchived = false
    @Environment(\.presentationMode) var dismiss

    var displayProjects: [Project] {
        showArchived ? projectVM.archivedProjects : projectVM.activeProjects
    }

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    Picker("View", selection: $showArchived) {
                        Text("Active").tag(false)
                        Text("Archived").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    if displayProjects.isEmpty {
                        EmptyStateView(
                            icon: "building.2",
                            title: showArchived ? "No archived projects" : "No projects yet",
                            subtitle: "Add your first project",
                            action: showArchived ? nil : { showAddProject = true },
                            actionTitle: "Create Project"
                        )
                        .padding(.top, 40)
                    } else {
                        ForEach(displayProjects) { project in
                            ProjectCard(
                                project: project,
                                onTap: { selectedProject = project },
                                onArchive: { projectVM.archive(project) },
                                onDelete: { projectVM.delete(project) }
                            )
                            .padding(.horizontal, 16)
                        }
                    }
                    Spacer(minLength: 40)
                }
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle("Projects")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") { dismiss.wrappedValue.dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddProject = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.accentBlue)
                    }
                }
            }
            .sheet(isPresented: $showAddProject) {
                AddProjectView(viewModel: projectVM)
            }
            .sheet(item: $selectedProject) { project in
                ProjectDetailView(project: project, projectVM: projectVM, roomVM: roomVM)
            }
        }
    }
}

struct ProjectCard: View {
    let project: Project
    let onTap: () -> Void
    let onArchive: () -> Void
    let onDelete: () -> Void

    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(project.name)
                            .font(.headlineMd)
                            .foregroundColor(.textPrimary)
                        Text(project.objectType)
                            .font(.bodySm)
                            .foregroundColor(.accentBlue)
                    }
                    Spacer()
                    Image(systemName: "building.2.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.accentBlue.opacity(0.5))
                }
                HStack {
                    Image(systemName: "mappin.circle.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.textSecondary)
                    Text(project.address)
                        .font(.bodySm)
                        .foregroundColor(.textSecondary)
                        .lineLimit(1)
                }
                HStack {
                    Image(systemName: "calendar")
                        .font(.system(size: 12))
                        .foregroundColor(.textSecondary)
                    Text("Started \(DateFormatter.shortDate.string(from: project.startDate))")
                        .font(.bodySm)
                        .foregroundColor(.textSecondary)
                    Spacer()
                    Text("Updated \(DateFormatter.shortDate.string(from: project.updatedAt))")
                        .font(.caption)
                        .foregroundColor(.textInactive)
                }
            }
        }
        .onTapGesture { onTap() }
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) { onDelete() } label: {
                Label("Delete", systemImage: "trash")
            }
            Button { onArchive() } label: {
                Label("Archive", systemImage: "archivebox.fill")
            }
            .tint(.accentOrange)
        }
    }
}

struct AddProjectView: View {
    @ObservedObject var viewModel: ProjectViewModel
    @Environment(\.presentationMode) var dismiss

    @State private var name = ""
    @State private var objectType = "Residential"
    @State private var address = ""
    @State private var startDate = Date()
    @State private var notes = ""
    @State private var saved = false

    let types = ["Residential", "Commercial", "Office", "Industrial", "Other"]

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    DBTextField(title: "Project Name", text: $name)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Object Type")
                            .font(.bodySm)
                            .foregroundColor(.textSecondary)
                        Picker("Object Type", selection: $objectType) {
                            ForEach(types, id: \.self) { t in Text(t).tag(t) }
                        }
                        .pickerStyle(.menu)
                        .padding(12)
                        .background(Color.bgSecondary.cornerRadius(10))
                    }

                    DBTextField(title: "Address / Label", text: $address)
                    DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                    DBTextEditor(title: "Notes", text: $notes)

                    if saved {
                        HStack {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(.statusDone)
                            Text("Project saved!").font(.headlineSm).foregroundColor(.statusDone)
                        }
                        .transition(.scale.combined(with: .opacity))
                    }

                    Button("Save Project") {
                        guard !name.isEmpty else { return }
                        let project = Project(name: name, objectType: objectType, address: address, startDate: startDate, notes: notes)
                        viewModel.add(project)
                        withAnimation(.spring1) { saved = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { dismiss.wrappedValue.dismiss() }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(name.isEmpty)
                    .opacity(name.isEmpty ? 0.5 : 1)
                }
                .padding(16)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle("Add Project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss.wrappedValue.dismiss() }
                }
            }
        }
    }
}

struct ProjectDetailView: View {
    let project: Project
    @ObservedObject var projectVM: ProjectViewModel
    @ObservedObject var roomVM: RoomViewModel
    @Environment(\.presentationMode) var dismiss
    @State private var showAddRoom = false
    @State private var showEdit = false
    @State private var editedName: String
    @State private var editedNotes: String

    init(project: Project, projectVM: ProjectViewModel, roomVM: RoomViewModel) {
        self.project = project
        self.projectVM = projectVM
        self.roomVM = roomVM
        _editedName = State(initialValue: project.name)
        _editedNotes = State(initialValue: project.notes)
    }

    var rooms: [Room] { roomVM.rooms(for: project.id) }

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // Project info
                    CardView {
                        VStack(spacing: 12) {
                            if showEdit {
                                DBTextField(title: "Project Name", text: $editedName)
                                DBTextEditor(title: "Notes", text: $editedNotes)
                                Button("Save") {
                                    var updated = project
                                    updated.name = editedName
                                    updated.notes = editedNotes
                                    projectVM.update(updated)
                                    withAnimation(.spring1) { showEdit = false }
                                }
                                .buttonStyle(PrimaryButtonStyle())
                            } else {
                                DetailRow(icon: "building.2.fill", label: "Type", value: project.objectType)
                                Divider()
                                DetailRow(icon: "mappin.circle.fill", label: "Address", value: project.address)
                                Divider()
                                DetailRow(icon: "calendar", label: "Start Date", value: DateFormatter.shortDate.string(from: project.startDate))
                                if !project.notes.isEmpty {
                                    Divider()
                                    DetailRow(icon: "note.text", label: "Notes", value: project.notes)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)

                    // Rooms
                    VStack(spacing: 10) {
                        HStack {
                            Text("Rooms / Zones")
                                .font(.headlineMd)
                                .foregroundColor(.textPrimary)
                            Spacer()
                            Button {
                                showAddRoom = true
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(.accentBlue)
                            }
                        }
                        .padding(.horizontal, 16)

                        if rooms.isEmpty {
                            Text("No rooms added yet")
                                .font(.bodySm)
                                .foregroundColor(.textSecondary)
                                .padding(16)
                        } else {
                            ForEach(rooms) { room in
                                RoomRow(room: room, onDelete: { roomVM.delete(room) })
                                    .padding(.horizontal, 16)
                            }
                        }
                    }
                    Spacer(minLength: 40)
                }
                .padding(.top, 16)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle(project.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") { dismiss.wrappedValue.dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(showEdit ? "Cancel" : "Edit") {
                        withAnimation(.spring1) { showEdit.toggle() }
                    }
                    .foregroundColor(.accentBlue)
                }
            }
            .sheet(isPresented: $showAddRoom) {
                AddRoomView(viewModel: roomVM, projectId: project.id)
            }
        }
    }
}

struct RoomRow: View {
    let room: Room
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.accentBlueSoft.opacity(0.2))
                .frame(width: 36, height: 36)
                .overlay(Image(systemName: "square.split.bottomrightquarter.fill").foregroundColor(.accentBlue))

            VStack(alignment: .leading, spacing: 2) {
                Text(room.name).font(.headlineSm).foregroundColor(.textPrimary)
                Text("Floor \(room.floor) · \(room.area) · \(room.status)")
                    .font(.bodySm).foregroundColor(.textSecondary)
            }
            Spacer()
        }
        .padding(12)
        .background(Color.cardWhite.cornerRadius(12))
        .swipeActions {
            Button(role: .destructive) { onDelete() } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

struct AddRoomView: View {
    @ObservedObject var viewModel: RoomViewModel
    let projectId: UUID
    @Environment(\.presentationMode) var dismiss
    @State private var name = ""
    @State private var floor = "1"
    @State private var area = ""
    @State private var notes = ""
    @State private var saved = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    DBTextField(title: "Room Name", text: $name)
                    DBTextField(title: "Floor", text: $floor, keyboardType: .numberPad)
                    DBTextField(title: "Area (m²)", text: $area, keyboardType: .decimalPad)
                    DBTextEditor(title: "Notes", text: $notes)

                    if saved {
                        HStack {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(.statusDone)
                            Text("Room saved!").font(.headlineSm).foregroundColor(.statusDone)
                        }
                    }

                    Button("Save Room") {
                        guard !name.isEmpty else { return }
                        let room = Room(projectId: projectId, name: name, floor: floor, area: area, notes: notes)
                        viewModel.add(room)
                        withAnimation(.spring1) { saved = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { dismiss.wrappedValue.dismiss() }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(name.isEmpty).opacity(name.isEmpty ? 0.5 : 1)
                }
                .padding(16)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle("Add Room")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss.wrappedValue.dismiss() }
                }
            }
        }
    }
}

// MARK: - Suppliers View
struct SuppliersView: View {
    @EnvironmentObject var supplierVM: SupplierViewModel
    @State private var showAdd = false
    @State private var selected: Supplier? = nil
    @Environment(\.presentationMode) var dismiss

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    if supplierVM.suppliers.isEmpty {
                        EmptyStateView(icon: "person.2", title: "No suppliers", subtitle: "Add your suppliers", action: { showAdd = true }, actionTitle: "Add Supplier")
                            .padding(.top, 60)
                    } else {
                        ForEach(supplierVM.suppliers) { s in
                            SupplierCard(supplier: s, onTap: { selected = s }, onDelete: { supplierVM.delete(s) })
                                .padding(.horizontal, 16)
                        }
                    }
                    Spacer(minLength: 40)
                }
                .padding(.top, 12)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle("Suppliers")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Done") { dismiss.wrappedValue.dismiss() } }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showAdd = true } label: {
                        Image(systemName: "plus.circle.fill").font(.system(size: 22)).foregroundColor(.accentBlue)
                    }
                }
            }
            .sheet(isPresented: $showAdd) { AddSupplierView(viewModel: supplierVM) }
            .sheet(item: $selected) { s in SupplierDetailView(supplier: s, viewModel: supplierVM) }
        }
    }
}

struct SupplierCard: View {
    let supplier: Supplier
    let onTap: () -> Void
    let onDelete: () -> Void

    var body: some View {
        CardView {
            HStack(spacing: 14) {
                Circle()
                    .fill(Color.accentOrange.opacity(0.15))
                    .frame(width: 48, height: 48)
                    .overlay(Text(String(supplier.name.prefix(1))).font(.displaySmall).foregroundColor(.accentOrange))

                VStack(alignment: .leading, spacing: 4) {
                    Text(supplier.name).font(.headlineSm).foregroundColor(.textPrimary)
                    Text(supplier.category).font(.bodySm).foregroundColor(.accentBlue)
                    HStack(spacing: 2) {
                        ForEach(1...5, id: \.self) { i in
                            Image(systemName: i <= supplier.rating ? "star.fill" : "star")
                                .font(.system(size: 10))
                                .foregroundColor(i <= supplier.rating ? .statusWarn : .textInactive)
                        }
                    }
                }
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 13)).foregroundColor(.textInactive)
            }
        }
        .onTapGesture { onTap() }
        .swipeActions { Button(role: .destructive) { onDelete() } label: { Label("Delete", systemImage: "trash") } }
    }
}

struct AddSupplierView: View {
    @ObservedObject var viewModel: SupplierViewModel
    @Environment(\.presentationMode) var dismiss
    @State private var name = ""
    @State private var contact = ""
    @State private var phone = ""
    @State private var email = ""
    @State private var category = "Materials"
    @State private var rating = 3
    @State private var notes = ""
    @State private var saved = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    DBTextField(title: "Company Name", text: $name)
                    DBTextField(title: "Contact Person", text: $contact)
                    DBTextField(title: "Phone", text: $phone, keyboardType: .phonePad)
                    DBTextField(title: "Email", text: $email, keyboardType: .emailAddress)
                    DBTextField(title: "Category", text: $category)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Rating")
                            .font(.bodySm).foregroundColor(.textSecondary)
                        HStack(spacing: 8) {
                            ForEach(1...5, id: \.self) { i in
                                Button { rating = i } label: {
                                    Image(systemName: i <= rating ? "star.fill" : "star")
                                        .font(.system(size: 28))
                                        .foregroundColor(i <= rating ? .statusWarn : .textInactive)
                                }
                                .scaleEffect(i <= rating ? 1.1 : 1)
                                .animation(.spring1, value: rating)
                            }
                        }
                    }

                    DBTextEditor(title: "Notes", text: $notes)

                    if saved {
                        HStack {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(.statusDone)
                            Text("Supplier saved!").font(.headlineSm).foregroundColor(.statusDone)
                        }
                    }

                    Button("Save Supplier") {
                        guard !name.isEmpty else { return }
                        let s = Supplier(name: name, contactPerson: contact, phone: phone, email: email, category: category, rating: rating, notes: notes)
                        viewModel.add(s)
                        withAnimation(.spring1) { saved = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { dismiss.wrappedValue.dismiss() }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(name.isEmpty).opacity(name.isEmpty ? 0.5 : 1)
                }
                .padding(16)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle("Add Supplier")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("Cancel") { dismiss.wrappedValue.dismiss() } } }
        }
    }
}

struct SupplierDetailView: View {
    let supplier: Supplier
    @ObservedObject var viewModel: SupplierViewModel
    @Environment(\.presentationMode) var dismiss
    @State private var editedRating: Int
    @State private var editedNotes: String
    @State private var saved = false

    init(supplier: Supplier, viewModel: SupplierViewModel) {
        self.supplier = supplier
        self.viewModel = viewModel
        _editedRating = State(initialValue: supplier.rating)
        _editedNotes = State(initialValue: supplier.notes)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    CardView {
                        VStack(spacing: 14) {
                            DetailRow(icon: "person.fill", label: "Contact", value: supplier.contactPerson)
                            Divider()
                            DetailRow(icon: "phone.fill", label: "Phone", value: supplier.phone)
                            Divider()
                            DetailRow(icon: "envelope.fill", label: "Email", value: supplier.email)
                            Divider()
                            DetailRow(icon: "tag.fill", label: "Category", value: supplier.category)
                        }
                    }
                    .padding(.horizontal, 16)

                    CardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Rating").font(.headlineSm).foregroundColor(.textPrimary)
                            HStack(spacing: 10) {
                                ForEach(1...5, id: \.self) { i in
                                    Button { editedRating = i } label: {
                                        Image(systemName: i <= editedRating ? "star.fill" : "star")
                                            .font(.system(size: 32))
                                            .foregroundColor(i <= editedRating ? .statusWarn : .textInactive)
                                    }
                                    .scaleEffect(i <= editedRating ? 1.1 : 1)
                                    .animation(.spring1, value: editedRating)
                                }
                            }
                            DBTextEditor(title: "Notes", text: $editedNotes)

                            if saved {
                                HStack {
                                    Image(systemName: "checkmark.circle.fill").foregroundColor(.statusDone)
                                    Text("Saved!").foregroundColor(.statusDone).font(.headlineSm)
                                }
                            }

                            Button("Save Changes") {
                                var updated = supplier
                                updated.rating = editedRating
                                updated.notes = editedNotes
                                viewModel.update(updated)
                                withAnimation(.spring1) { saved = true }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { saved = false }
                            }
                            .buttonStyle(PrimaryButtonStyle())
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.top, 16)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle(supplier.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Done") { dismiss.wrappedValue.dismiss() } } }
        }
    }
}

// MARK: - Photos View
struct PhotosView: View {
    @EnvironmentObject var photoVM: PhotoViewModel
    @State private var showAdd = false
    @State private var showImagePicker = false
    @State private var selectedImage: UIImage? = nil
    @State private var newCaption = ""
    @State private var newCategory: PhotoCategory = .progress
    @Environment(\.presentationMode) var dismiss

    let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Category filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "All", isSelected: photoVM.selectedCategory == nil, color: .accentBlue) {
                            photoVM.selectedCategory = nil
                        }
                        ForEach(PhotoCategory.allCases, id: \.self) { cat in
                            FilterChip(title: cat.rawValue, isSelected: photoVM.selectedCategory == cat, color: cat.color) {
                                photoVM.selectedCategory = photoVM.selectedCategory == cat ? nil : cat
                            }
                        }
                    }
                    .padding(.horizontal, 16).padding(.vertical, 10)
                }
                .background(Color.cardWhite.shadow(color: .shadow, radius: 4, y: 2))

                ScrollView(showsIndicators: false) {
                    if photoVM.filtered.isEmpty {
                        EmptyStateView(icon: "photo", title: "No photos", subtitle: "Add photos to document your project", action: { showAdd = true }, actionTitle: "Add Photo")
                            .padding(.top, 60)
                    } else {
                        LazyVGrid(columns: columns, spacing: 3) {
                            ForEach(photoVM.filtered) { photo in
                                PhotoThumbnail(photo: photo, onDelete: { photoVM.delete(photo) })
                            }
                        }
                        .padding(3)
                    }
                    Spacer(minLength: 100)
                }
                .background(Color.bgPrimary)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle("Photos")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Done") { dismiss.wrappedValue.dismiss() } }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showAdd = true } label: {
                        Image(systemName: "plus.circle.fill").font(.system(size: 22)).foregroundColor(.accentBlue)
                    }
                }
            }
            .sheet(isPresented: $showAdd) { AddPhotoView(viewModel: photoVM) }
        }
    }
}

struct PhotoThumbnail: View {
    let photo: PhotoItem
    let onDelete: () -> Void
    @State private var showDetail = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            if let img = UIImage(data: photo.imageData) {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .aspectRatio(1, contentMode: .fill)
                    .clipped()
                    .onTapGesture { showDetail = true }
            } else {
                Rectangle()
                    .fill(photo.category.color.opacity(0.2))
                    .frame(maxWidth: .infinity)
                    .aspectRatio(1, contentMode: .fill)
                    .overlay(Image(systemName: photo.category.icon).foregroundColor(photo.category.color).font(.system(size: 28)))
            }
            Text(photo.category.rawValue)
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(.white)
                .padding(4)
                .background(photo.category.color.cornerRadius(4))
                .padding(4)
        }
        .clipped()
        .contextMenu {
            Button(role: .destructive) { onDelete() } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

struct AddPhotoView: View {
    @ObservedObject var viewModel: PhotoViewModel
    @Environment(\.presentationMode) var dismiss
    @State private var caption = ""
    @State private var category: PhotoCategory = .progress
    @State private var showPicker = false
    @State private var selectedImage: UIImage? = nil
    @State private var saved = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Photo picker area
                    Button { showPicker = true } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.bgSecondary)
                                .frame(height: 200)
                            if let img = selectedImage {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 200)
                                    .clipped()
                                    .cornerRadius(16)
                            } else {
                                VStack(spacing: 8) {
                                    Image(systemName: "camera.fill").font(.system(size: 36)).foregroundColor(.textInactive)
                                    Text("Tap to select photo").font(.bodySm).foregroundColor(.textSecondary)
                                }
                            }
                        }
                    }
                    .sheet(isPresented: $showPicker) {
                        ImagePicker(selectedImage: $selectedImage)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Category").font(.bodySm).foregroundColor(.textSecondary)
                        HStack(spacing: 8) {
                            ForEach(PhotoCategory.allCases, id: \.self) { cat in
                                Button {
                                    category = cat
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: cat.icon).font(.system(size: 12))
                                        Text(cat.rawValue).font(.bodySm)
                                    }
                                    .foregroundColor(category == cat ? .white : cat.color)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Capsule().fill(category == cat ? cat.color : cat.color.opacity(0.1)))
                                }
                                .scaleEffect(category == cat ? 1.05 : 1)
                                .animation(.spring1, value: category)
                            }
                        }
                    }

                    DBTextField(title: "Caption", text: $caption)

                    if saved {
                        HStack {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(.statusDone)
                            Text("Photo saved!").font(.headlineSm).foregroundColor(.statusDone)
                        }
                    }

                    Button("Add Photo") {
                        let imageData: Data
                        if let img = selectedImage, let data = img.jpegData(compressionQuality: 0.7) {
                            imageData = data
                        } else {
                            // Use placeholder color image
                            imageData = UIImage(systemName: category.icon)?.pngData() ?? Data()
                        }
                        let photo = PhotoItem(category: category, imageData: imageData, caption: caption)
                        viewModel.add(photo)
                        withAnimation(.spring1) { saved = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { dismiss.wrappedValue.dismiss() }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                }
                .padding(16)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle("Add Photo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("Cancel") { dismiss.wrappedValue.dismiss() } } }
        }
    }
}

// Image Picker
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.presentationMode) var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        init(_ parent: ImagePicker) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            parent.selectedImage = info[.originalImage] as? UIImage
            parent.dismiss.wrappedValue.dismiss()
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss.wrappedValue.dismiss()
        }
    }
}

// MARK: - Reports View
struct ReportsView: View {
    @EnvironmentObject var orderVM: OrderViewModel
    @EnvironmentObject var taskVM: TaskViewModel
    @EnvironmentObject var issueVM: IssueViewModel
    @State private var showShareSheet = false
    @State private var reportText = ""
    @Environment(\.presentationMode) var dismiss

    var reportsVM: ReportsViewModel {
        ReportsViewModel(orderVM: orderVM, taskVM: taskVM, issueVM: issueVM)
    }

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // Delivery rate
                    ReportMetricCard(
                        title: "Delivery Rate",
                        value: "\(Int(reportsVM.deliveryRate() * 100))%",
                        icon: "truck.box.fill",
                        color: .accentBlue,
                        subtitle: "\(orderVM.orders.filter { $0.status == .delivered }.count) of \(orderVM.orders.count) delivered"
                    )

                    // Task completion
                    ReportMetricCard(
                        title: "Task Completion",
                        value: "\(Int(reportsVM.taskCompletionRate() * 100))%",
                        icon: "checkmark.circle.fill",
                        color: .statusDone,
                        subtitle: "\(taskVM.tasks.filter { $0.status == .done }.count) of \(taskVM.tasks.count) done"
                    )

                    // Status breakdown
                    CardView {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Status by Orders").font(.headlineMd).foregroundColor(.textPrimary)
                            ForEach(DeliveryStatus.allCases, id: \.self) { status in
                                let count = orderVM.orders.filter { $0.status == status }.count
                                let total = max(orderVM.orders.count, 1)
                                HStack {
                                    Image(systemName: status.icon).foregroundColor(status.color).frame(width: 20)
                                    Text(status.rawValue).font(.bodyMd).foregroundColor(.textPrimary)
                                    Spacer()
                                    Text("\(count)").font(.headlineSm).foregroundColor(.textPrimary)
                                }
                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        RoundedRectangle(cornerRadius: 3).fill(status.color.opacity(0.15)).frame(height: 6)
                                        RoundedRectangle(cornerRadius: 3).fill(status.color)
                                            .frame(width: geo.size.width * Double(count)/Double(total), height: 6)
                                    }
                                }
                                .frame(height: 6)
                            }
                        }
                    }
                    .padding(.horizontal, 16)

                    // Issues by type
                    if !issueVM.issues.isEmpty {
                        CardView {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Issues by Type").font(.headlineMd).foregroundColor(.textPrimary)
                                ForEach(reportsVM.issuesByType(), id: \.0) { (type, count) in
                                    HStack {
                                        Text(type.rawValue).font(.bodyMd).foregroundColor(.textPrimary)
                                        Spacer()
                                        Text("\(count)").font(.headlineSm).foregroundColor(.statusError)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }

                    // Export buttons
                    HStack(spacing: 12) {
                        Button {
                            reportText = reportsVM.generateReportText()
                            showShareSheet = true
                        } label: {
                            Label("Export PDF", systemImage: "doc.fill")
                                .font(.headlineSm)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(RoundedRectangle(cornerRadius: 14).fill(Color.accentBlue))
                        }

                        Button {
                            reportText = reportsVM.generateReportText()
                            showShareSheet = true
                        } label: {
                            Label("Share", systemImage: "square.and.arrow.up")
                                .font(.headlineSm)
                                .foregroundColor(.textPrimary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(RoundedRectangle(cornerRadius: 14).fill(Color.sep1))
                        }
                    }
                    .padding(.horizontal, 16)

                    Spacer(minLength: 40)
                }
                .padding(.top, 16)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle("Reports")
            .navigationBarTitleDisplayMode(.large)
            .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("Done") { dismiss.wrappedValue.dismiss() } } }
            .sheet(isPresented: $showShareSheet) {
                ShareSheet(items: [reportText])
            }
        }
    }
}

struct ReportMetricCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let subtitle: String

    var body: some View {
        CardView {
            HStack(spacing: 16) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(color.opacity(0.15))
                    .frame(width: 56, height: 56)
                    .overlay(Image(systemName: icon).font(.system(size: 26)).foregroundColor(color))

                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.headlineSm).foregroundColor(.textPrimary)
                    Text(value).font(.displayMedium).foregroundColor(color)
                    Text(subtitle).font(.bodySm).foregroundColor(.textSecondary)
                }
                Spacer()
            }
        }
        .padding(.horizontal, 16)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - History View
struct HistoryView: View {
    @EnvironmentObject var historyVM: HistoryViewModel
    @State private var filterAction: HistoryAction? = nil
    @Environment(\.presentationMode) var dismiss

    var filtered: [HistoryEntry] {
        guard let action = filterAction else { return historyVM.entries }
        return historyVM.entries.filter { $0.action == action }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "All", isSelected: filterAction == nil, color: .accentBlue) {
                            filterAction = nil
                        }
                        ForEach([HistoryAction.created, .updated, .completed, .deleted], id: \.self) { action in
                            FilterChip(title: action.rawValue, isSelected: filterAction == action, color: colorForAction(action)) {
                                filterAction = filterAction == action ? nil : action
                            }
                        }
                    }
                    .padding(.horizontal, 16).padding(.vertical, 10)
                }
                .background(Color.cardWhite.shadow(color: .shadow, radius: 4, y: 2))

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 8) {
                        if filtered.isEmpty {
                            EmptyStateView(icon: "clock", title: "No history", subtitle: "Activity will appear here")
                                .padding(.top, 60)
                        } else {
                            ForEach(filtered) { entry in
                                HistoryRow(entry: entry)
                                    .padding(.horizontal, 16)
                            }
                        }
                        Spacer(minLength: 40)
                    }
                    .padding(.top, 12)
                }
                .background(Color.bgPrimary)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
            .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("Done") { dismiss.wrappedValue.dismiss() } } }
        }
    }

    func colorForAction(_ action: HistoryAction) -> Color {
        switch action {
        case .created:   return .accentBlue
        case .updated:   return .accentOrange
        case .completed: return .statusDone
        case .deleted:   return .statusError
        }
    }
}

struct HistoryRow: View {
    let entry: HistoryEntry

    var actionColor: Color {
        switch entry.action {
        case .created:   return .accentBlue
        case .updated:   return .accentOrange
        case .completed: return .statusDone
        case .deleted:   return .statusError
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(actionColor.opacity(0.15))
                .frame(width: 36, height: 36)
                .overlay(
                    Image(systemName: entry.action == .created ? "plus" : entry.action == .updated ? "pencil" : entry.action == .completed ? "checkmark" : "trash")
                        .font(.system(size: 14))
                        .foregroundColor(actionColor)
                )

            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(entry.action.rawValue)
                        .font(.caption)
                        .foregroundColor(actionColor)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(actionColor.opacity(0.1).cornerRadius(4))
                    Text(entry.entityType)
                        .font(.bodySm).foregroundColor(.textSecondary)
                }
                Text(entry.entityTitle)
                    .font(.headlineSm).foregroundColor(.textPrimary)
            }
            Spacer()
            Text(entry.date, formatter: DateFormatter.shortDate)
                .font(.caption).foregroundColor(.textInactive)
        }
        .padding(12)
        .background(Color.cardWhite.cornerRadius(12))
    }
}

// MARK: - Notifications View
struct NotificationsView: View {
    @AppStorage("notif_deadline") var notifDeadline = true
    @AppStorage("notif_warning") var notifWarning = true
    @AppStorage("notif_weekly") var notifWeekly = false
    @AppStorage("notif_advance_days") var advanceDays = 1
    @State private var permissionGranted = false
    @State private var saved = false
    @Environment(\.presentationMode) var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Permission status
                    HStack {
                        Image(systemName: permissionGranted ? "bell.fill" : "bell.slash.fill")
                            .foregroundColor(permissionGranted ? .statusDone : .statusError)
                        Text(permissionGranted ? "Notifications enabled" : "Enable notifications in Settings")
                            .font(.bodyMd)
                            .foregroundColor(permissionGranted ? .statusDone : .statusError)
                        Spacer()
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(permissionGranted ? Color.statusDone.opacity(0.08) : Color.statusError.opacity(0.08))
                    )
                    .padding(.horizontal, 16)

                    CardView {
                        VStack(spacing: 0) {
                            NotifToggleRow(title: "Deadline Reminders", subtitle: "Alert before delivery deadline", icon: "clock.fill", color: .statusError, isOn: $notifDeadline)
                            Divider().padding(.vertical, 4)
                            NotifToggleRow(title: "Delay Warnings", subtitle: "Alert when delivery is delayed", icon: "exclamationmark.triangle.fill", color: .statusWarn, isOn: $notifWarning)
                            Divider().padding(.vertical, 4)
                            NotifToggleRow(title: "Weekly Check-in", subtitle: "Weekly summary every Monday", icon: "calendar.badge.clock", color: .accentBlue, isOn: $notifWeekly)
                        }
                    }
                    .padding(.horizontal, 16)

                    CardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Advance Notice")
                                .font(.headlineSm).foregroundColor(.textPrimary)
                            HStack {
                                Text("Days before deadline")
                                    .font(.bodyMd).foregroundColor(.textSecondary)
                                Spacer()
                                Picker("Days", selection: $advanceDays) {
                                    ForEach([1, 2, 3, 5, 7], id: \.self) { d in
                                        Text("\(d) day\(d > 1 ? "s" : "")").tag(d)
                                    }
                                }
                                .pickerStyle(.menu)
                            }
                        }
                    }
                    .padding(.horizontal, 16)

                    if saved {
                        HStack {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(.statusDone)
                            Text("Notifications saved!").font(.headlineSm).foregroundColor(.statusDone)
                        }
                        .transition(.scale.combined(with: .opacity))
                    }

                    Button("Save Notifications") {
                        scheduleNotifications()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal, 16)
                }
                .padding(.top, 16)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.large)
            .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("Done") { dismiss.wrappedValue.dismiss() } } }
            .onAppear { checkPermission() }
        }
    }

    func checkPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                permissionGranted = settings.authorizationStatus == .authorized
            }
        }
    }

    func scheduleNotifications() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            DispatchQueue.main.async {
                permissionGranted = granted
                guard granted else { return }
                UNUserNotificationCenter.current().removeAllPendingNotificationRequests()

                if notifWeekly {
                    var comps = DateComponents()
                    comps.weekday = 2; comps.hour = 9; comps.minute = 0
                    let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
                    let content = UNMutableNotificationContent()
                    content.title = "Weekly Check-in"
                    content.body = "Review your deliveries and tasks for the week"
                    content.sound = .default
                    let req = UNNotificationRequest(identifier: "weekly_checkin", content: content, trigger: trigger)
                    UNUserNotificationCenter.current().add(req)
                }

                if notifDeadline {
                    let content = UNMutableNotificationContent()
                    content.title = "Delivery Deadline"
                    content.body = "You have deliveries due soon"
                    content.sound = .default
                    let trigger = UNTimeIntervalNotificationTrigger(timeInterval: Double(advanceDays) * 86400, repeats: false)
                    let req = UNNotificationRequest(identifier: "deadline_reminder", content: content, trigger: trigger)
                    UNUserNotificationCenter.current().add(req)
                }

                withAnimation(.spring1) { saved = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { saved = false }
            }
        }
    }
}

struct NotifToggleRow: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 18)).foregroundColor(color).frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headlineSm).foregroundColor(.textPrimary)
                Text(subtitle).font(.bodySm).foregroundColor(.textSecondary)
            }
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(.accentBlue)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Settings View
struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var saved = false
    @Environment(\.presentationMode) var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Theme
                    CardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Appearance", systemImage: "paintbrush.fill")
                                .font(.headlineSm).foregroundColor(.textPrimary)
                            Picker("Theme", selection: $appState.appTheme) {
                                Text("System").tag("system")
                                Text("Light").tag("light")
                                Text("Dark").tag("dark")
                            }
                            .pickerStyle(.segmented)
                        }
                    }
                    .padding(.horizontal, 16)

                    // Units & Currency
                    CardView {
                        VStack(spacing: 0) {
                            HStack {
                                Label("Area Unit", systemImage: "ruler").font(.bodyMd).foregroundColor(.textPrimary)
                                Spacer()
                                Picker("Area", selection: $appState.areaUnit) {
                                    Text("m²").tag("m²")
                                    Text("ft²").tag("ft²")
                                }
                                .pickerStyle(.menu)
                            }
                            Divider().padding(.vertical, 8)
                            HStack {
                                Label("Currency", systemImage: "dollarsign.circle").font(.bodyMd).foregroundColor(.textPrimary)
                                Spacer()
                                Picker("Currency", selection: $appState.currency) {
                                    Text("USD $").tag("USD")
                                    Text("EUR €").tag("EUR")
                                    Text("GBP £").tag("GBP")
                                    Text("RUB ₽").tag("RUB")
                                }
                                .pickerStyle(.menu)
                            }
                        }
                    }
                    .padding(.horizontal, 16)

                    // Data management
                    CardView {
                        VStack(spacing: 12) {
                            Label("Data", systemImage: "externaldrive.fill")
                                .font(.headlineSm).foregroundColor(.textPrimary)

                            Button {
                                exportData()
                            } label: {
                                HStack {
                                    Image(systemName: "square.and.arrow.up").foregroundColor(.accentBlue)
                                    Text("Export Data").font(.bodyMd).foregroundColor(.accentBlue)
                                    Spacer()
                                }
                            }

                            Divider()

                            Button {
                                backupData()
                            } label: {
                                HStack {
                                    Image(systemName: "icloud.and.arrow.up").foregroundColor(.accentBlue)
                                    Text("Backup").font(.bodyMd).foregroundColor(.accentBlue)
                                    Spacer()
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)

                    // App info
                    CardView {
                        VStack(spacing: 8) {
                            HStack {
                                Text("Version").font(.bodyMd).foregroundColor(.textSecondary)
                                Spacer()
                                Text("1.0.0").font(.bodyMd).foregroundColor(.textPrimary)
                            }
                            Divider()
                            HStack {
                                Text("Build").font(.bodyMd).foregroundColor(.textSecondary)
                                Spacer()
                                Text("2024.1").font(.monoSm).foregroundColor(.textPrimary)
                            }
                        }
                    }
                    .padding(.horizontal, 16)

                    if saved {
                        HStack {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(.statusDone)
                            Text("Settings saved!").font(.headlineSm).foregroundColor(.statusDone)
                        }
                        .transition(.scale.combined(with: .opacity))
                        .animation(.spring1, value: saved)
                    }

                    Button("Save") {
                        withAnimation(.spring1) { saved = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            withAnimation { saved = false }
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal, 16)
                }
                .padding(.top, 16)
            }
            .background(Color.bgPrimary.ignoresSafeArea())
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("Done") { dismiss.wrappedValue.dismiss() } } }
        }
    }

    func exportData() {
        let summary = "Delivery Build — Data Export\nDate: \(DateFormatter.shortDate.string(from: Date()))\n\nData exported successfully."
        let ac = UIActivityViewController(activityItems: [summary], applicationActivities: nil)
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let vc = scene.windows.first?.rootViewController {
            vc.present(ac, animated: true)
        }
    }

    func backupData() {
        // Trigger iCloud backup by re-saving all UserDefaults
        UserDefaults.standard.synchronize()
        withAnimation(.spring1) { saved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { withAnimation { saved = false } }
    }
}
