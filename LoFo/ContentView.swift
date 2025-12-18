import SwiftUI
import SwiftData
import PhotosUI
import CoreML
import Vision

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var items: [Item]
    @State private var searchText = ""
    @State private var selectedTab = 0
    @State private var sortOption: SortOption = .date
    @State private var selectedCategory: String? = nil
    @State private var selectedItem: Item? = nil
    @State private var isGetter = false
    @State private var isAddingItem = false
    @State private var isAdmin = false
    @State private var isShowingLogin = false
    @State private var isSearching = false

    
    
    var body: some View {
        
        NavigationView {
            
            VStack (alignment: .leading, spacing: 12){
                
                Picker("Item Status", selection: $selectedTab) {
                    Text("Found").tag(0)
                    Text("Claimed").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .frame(width: 300)
                .frame(maxWidth: .infinity, alignment: .center)
                
                HStack {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        
                        TextField("Search items...", text: $searchText, onEditingChanged: { isEditing in
                            withAnimation {
                                isSearching = isEditing
                            }
                            
                        })
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .submitLabel(.search)
                        .onSubmit {
                            isSearching = true
                        }
                        
                        // Clear button (x)
                        if !searchText.isEmpty {
                            Button(action: {
                                searchText = ""
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .animation(.easeInOut(duration: 0.2), value: searchText)
                    .padding(10)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    
                    // Cancel button
                    if isSearching {
                        Button("Cancel") {
                            withAnimation {
                                isSearching = false
                                searchText = ""
                                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                            }
                        }
                        .foregroundColor(.blue)
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                    }
                }
                .padding(.horizontal)
                
                
                let filteredItems = sortedAndFilteredItems()

                Group {
                    if filteredItems.isEmpty && isSearching {
                        VStack(spacing: 12) {
                            Image("NotFound")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 300, height: 300)
                                .padding()

                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        VStack (spacing: 0){
                            Divider()
                            List(filteredItems, id: \.id) { item in
                                ItemCardView(item: item, showClaimedDate: selectedTab == 1)
                                    .onTapGesture {
                                        selectedItem = item
                                        isGetter.toggle()
                                    }
                                    .listRowSeparator(.hidden)
                                    .listRowInsets(EdgeInsets())
                            }
                            .listStyle(.plain)
                        }
                    }
                }

            }
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                   
                    if !isAdmin {
                        Color.clear
                            .frame(width: 90, height: 30)
                            .contentShape(Rectangle())
                            .onLongPressGesture(minimumDuration: 1) {
                                    isShowingLogin = true
                            }
                        
                    } else {
                        Button("Logout") {
                            isAdmin.toggle()
                        }
                    }

                    
                    Menu {
                        Section(header: Text("Sort By")) {
                            Button("Alphabetical") { sortOption = .alphabetical }
                            Button("Date Found") { sortOption = .date }
                        }

                        Section(header: Text("Filter By Category")) {
                            Button("All") { selectedCategory = nil }
                            Button("Electronics") { selectedCategory = "Electronics" }
                            Button("Clothing") { selectedCategory = "Clothing" }
                            Button("Accessories") { selectedCategory = "Accessories" }
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }

                
                if isAdmin {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: { isAddingItem = true }) {
                            Image(systemName: "plus")
                        }
                    }
                }
            }
            
            .sheet(isPresented: $isShowingLogin) {
                AdminLoginView(isAdmin: $isAdmin)
            }
            .sheet(item: $selectedItem) { item in
                ItemDetailView(item: item, isAdmin : isAdmin)
            }
            .sheet(isPresented: $isAddingItem) {
                AddItemView(isPresented: $isAddingItem)
            }
        }
        .preferredColorScheme(.light)
    }

    func sortedAndFilteredItems() -> [Item] {
        var filtered = items.filter { selectedTab == 0 ? !$0.isClaimed : $0.isClaimed }
        
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }
        
        if !searchText.isEmpty {
            filtered = filtered.filter { $0.itemName.localizedCaseInsensitiveContains(searchText) }
        }
        
        switch sortOption {
        case .alphabetical:
            return filtered.sorted { $0.itemName < $1.itemName }
        case .date:
            return filtered.sorted { $0.dateFound > $1.dateFound }
        }
    }
    
    func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}



func formattedDate(_ date: Date) -> String {
      let formatter = DateFormatter()
      formatter.dateStyle = .medium
      return formatter.string(from: date)
  }
   


enum SortOption {
  case alphabetical, date
}

#Preview {
    let config = ModelConfiguration()
        let container = try! ModelContainer(for: Item.self, configurations: config)

        for item in Item.dummyData() {
            container.mainContext.insert(item)
        }

        return ContentView()
            .modelContainer(container)
}

