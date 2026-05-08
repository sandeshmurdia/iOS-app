import SwiftUI
import ZipyiOS

struct Product: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let price: Double
    let imageURL: String
    let description: String
    let category: String
    let rating: Double
    let reviewCount: Int
    let isFeatured: Bool
    let discount: Double?
    let colors: [String]
    let sizes: [String]
}

class HomeViewModel: ObservableObject {
    @Published var products: [Product] = []
    @Published var isLoading = false
    @Published var searchText = ""
    @Published var selectedCategory: String?
    @Published var sortOption: SortOption = .featured
    @Published var currentPage = 1
    @Published var hasMorePages = true
    @Published var showingError = false
    @Published var errorMessage = ""
    @Published var networkResponse: String = ""  // Added for API responses
    
    private let itemsPerPage = 10
    private var allProducts: [Product] = []
    
    enum SortOption: String, CaseIterable {
        case featured = "Featured"
        case priceLowToHigh = "Price: Low to High"
        case priceHighToLow = "Price: High to Low"
        case newest = "Newest"
        case highestRated = "Highest Rated"
    }
    
    var categories: [String] {
        Array(Set(products.map { $0.category })).sorted()
    }
    
    var filteredProducts: [Product] {
        var filtered = products
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        
        // Apply category filter
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }
        
        // Apply sorting
        switch sortOption {
        case .featured:
            filtered.sort { $0.rating > $1.rating }
        case .priceLowToHigh:
            filtered.sort { $0.price < $1.price }
        case .priceHighToLow:
            filtered.sort { $0.price > $1.price }
        case .newest:
            filtered.sort { $0.id.uuidString > $1.id.uuidString }
        case .highestRated:
            filtered.sort { $0.rating > $1.rating }
        }
        
        return filtered
    }
    
    var paginatedProducts: [Product] {
        guard !filteredProducts.isEmpty else { return [] }
        let startIndex = (currentPage - 1) * itemsPerPage
        let endIndex = min(startIndex + itemsPerPage, filteredProducts.count)
        guard startIndex < endIndex else { return [] }
        return Array(filteredProducts[startIndex..<endIndex])
    }
    
    init() {
        loadProducts()
    }
    
    func loadProducts() {
        guard products.isEmpty else { return }
        isLoading = true
        
        // Simulate API call with more products
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else { return }
            
            do {
            self.allProducts = [
                // Sports Category
                    Product(name: "Nike Air Max", price: 129.99, imageURL: "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRboli_WXAxAOH8xv0JlflAkRW00s9P0tYL0Q&s", description: "Comfortable running shoes for professional athletes", category: "Sports", rating: 4.5, reviewCount: 45, isFeatured: true, discount: 0.1, colors: ["Black", "White", "Red"], sizes: ["US 7", "US 8", "US 9", "US 10"]),
              
                // Electronics Category
                    Product(name: "iPhone 13 Pro", price: 999.99, imageURL: "https://www.apple.com/v/iphone-16/f/images/overview/apple-intelligence/apple_intelligence_endframe__ewm1810mnb0i_xlarge.jpg", description: "Latest iPhone with Pro camera system", category: "Electronics", rating: 4.8, reviewCount: 128, isFeatured: true, discount: nil, colors: ["Graphite", "Gold", "Silver"], sizes: ["128GB", "256GB", "512GB"]),
               
                // Home Category
                    Product(name: "Coffee Maker", price: 79.99, imageURL: "https://media.cnn.com/api/v1/images/stellar/prod/150929101049-black-coffee-stock.jpg?q=w_3000,h_3074,x_0,y_0,c_fill", description: "Automatic coffee maker with timer", category: "Home", rating: 4.6, reviewCount: 156, isFeatured: true, discount: 0.25, colors: ["Black", "Silver"], sizes: ["12-Cup"]),
                  
                    // Fashion Category
                    Product(name: "Designer Watch", price: 299.99, imageURL: "https://fossil.scene7.com/is/image/FossilPartners/FS5380_main?$sfcc_fos_medium$", description: "Luxury analog watch", category: "Fashion", rating: 4.6, reviewCount: 89, isFeatured: true, discount: nil, colors: ["Gold", "Silver", "Rose Gold"], sizes: ["One Size"]),
                          ]
            
            self.products = self.allProducts
                
                // Log success
                Zipy.logMessage("Products loaded successfully: \(self.products.count) items")
            } catch {
                self.showingError = true
                self.errorMessage = "Failed to load products"
                
                // Log error
                let error = NSError(
                    domain: "com.ecommerce.products",
                    code: 500,
                    userInfo: [
                        NSLocalizedDescriptionKey: "Failed to load products",
                        "errorType": "DataError",
                        "severity": "high"
                    ]
                )
                Zipy.logError("Failed to load products", exceptionObj: error)
            }
            
            self.isLoading = false
        }
    }
    
    func loadMoreIfNeeded(currentProduct product: Product) {
        guard let index = paginatedProducts.firstIndex(of: product) else { return }
        
        let thresholdIndex = paginatedProducts.index(paginatedProducts.endIndex, offsetBy: -3)
        if index == thresholdIndex {
        currentPage += 1
        }
    }
    
    // MARK: - API Test Methods
    
    func performGetSuccess() {
        let url = URL(string: "https://jsonplaceholder.typicode.com/posts/1")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Error: \(error)")
                    self?.networkResponse = "Error: \(error.localizedDescription)"
                    return
                }
                
                if let data = data,
                   let json = try? JSONSerialization.jsonObject(with: data) {
                    print("Success: \(json)")
                    self?.networkResponse = "GET Success: \(json)"
                }
            }
        }.resume()
    }
    
    func performGetFail() {
        let url = URL(string: "https://jsonplaceholder.typicode.com/invalid")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Expected error: \(error)")
                    self?.networkResponse = "Expected error: \(error.localizedDescription)"
                    return
                }
                
                if let httpResponse = response as? HTTPURLResponse {
                    print("Status code: \(httpResponse.statusCode)")
                    self?.networkResponse = "GET Fail - Status code: \(httpResponse.statusCode)"
                }
            }
        }.resume()
    }
    
    func performPostSuccess() {
        let url = URL(string: "https://jsonplaceholder.typicode.com/posts")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "title": "Test Post",
            "body": "This is a test post",
            "userId": 1
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Error: \(error)")
                    self?.networkResponse = "Error: \(error.localizedDescription)"
                    return
                }
                
                if let data = data,
                   let json = try? JSONSerialization.jsonObject(with: data) {
                    print("Success: \(json)")
                    self?.networkResponse = "POST Success: \(json)"
                }
            }
        }.resume()
    }
    
    func performPostFail() {
        let url = URL(string: "https://jsonplaceholder.typicode.com/ddddposts")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "title": "Test Post",
            "body": "This is a test post",
            "userId": 1
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Error: \(error)")
                    self?.networkResponse = "Error: \(error.localizedDescription)"
                    return
                }
                
                if let data = data,
                   let json = try? JSONSerialization.jsonObject(with: data) {
                    print("Success: \(json)")
                    self?.networkResponse = "POST Fail - Unexpected success: \(json)"
                }
            }
        }.resume()
    }
}

struct NetworkButtonStyle: ButtonStyle {
    let color: Color
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(color)
            .foregroundColor(.white)
            .cornerRadius(8)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
    }
}

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var selectedProduct: Product?
    @State private var showingFilters = false
    @State private var showingCart = false
    @State private var selectedTab = "All"
    @State private var selectedCategory: String? = nil
    
    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.white.ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Search and Cart Header
                        HStack(spacing: 12) {
                            SearchBar(text: $viewModel.searchText)
                            
                            Button(action: { 
                                    NSException(name: .internalInconsistencyException, reason: "Cart crash triggered", userInfo: nil).raise()
}) {
                                ZStack {
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 40, height: 40)
                                        .shadow(color: Color.black.opacity(0.1), radius: 4)
                                    
                                    Image(systemName: "cart")
                                        .font(.system(size: 16))
                                        .foregroundColor(.black)
                                    
                                    // Cart badge
                                    if !viewModel.products.isEmpty {
                                        Circle()
                                            .fill(Color.red)
                                            .frame(width: 16, height: 16)
                                            .overlay(
                                                Text("2")
                                                    .font(.system(size: 10, weight: .semibold))
                                                    .foregroundColor(.white)
                                            )
                                            .offset(x: 8, y: -8)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)
                        
                        // Categories
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 20) {
                                CategoryButton(
                                    title: "All",
                                    isSelected: selectedTab == "All",
                                    action: { selectedTab = "All" },
                                    viewModel: viewModel
                                )
                                
                                ForEach(viewModel.categories, id: \.self) { category in
                                    CategoryButton(
                                        title: category,
                                        isSelected: selectedTab == category,
                                        action: { selectedTab = category },
                                        viewModel: viewModel
                                    )
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        // Products Grid
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(viewModel.paginatedProducts.filter {
                                selectedTab == "All" ? true : $0.category == selectedTab
                            }) { product in
                                ProductCard(product: product)
                                    .onTapGesture {
                                        selectedProduct = product
                                    }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .navigationTitle("Discover")
                .navigationBarTitleDisplayMode(.large)
            }
            .sheet(item: $selectedProduct) { product in
                ProductDetailView(product: product)
            }
        }
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
                .font(.system(size: 16))
            
            TextField("Search products...", text: $text)
                .font(.system(size: 16))
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                        .font(.system(size: 16))
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(UIColor.systemGray6))
        .cornerRadius(8)
    }
}

struct CategoryButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    @ObservedObject var viewModel: HomeViewModel
    
    var body: some View {
        Button(action: {
            action()
            // Perform API calls based on category
            switch title {
            case "Fashion":
                viewModel.performGetSuccess()
            case "Electronics":
                viewModel.performPostSuccess()
            case "Sports":
                viewModel.performGetFail()
            case "Home":
                viewModel.performPostFail()
            default:
                break
            }
        }) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .white : .black)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.red : Color.clear)
                .cornerRadius(20)
        }
    }
}

struct ProductCard: View {
    let product: Product
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Product Image
            if #available(iOS 15.0, *) {
                AsyncImage(url: URL(string: product.imageURL)) { phase in
                    switch phase {
                    case .empty:
                        Rectangle()
                            .fill(Color(UIColor.systemGray6))
                            .overlay(
                                Image(systemName: "photo")
                                    .font(.system(size: 30))
                                    .foregroundColor(.gray)
                            )
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    case .failure:
                        Rectangle()
                            .fill(Color(UIColor.systemGray6))
                            .overlay(
                                Image(systemName: "photo")
                                    .font(.system(size: 30))
                                    .foregroundColor(.gray)
                            )
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(height: 180)
            .frame(maxWidth: .infinity)
                .clipped()
                .cornerRadius(8)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                if product.discount != nil {
                    Text("SALE")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.red)
                }
                
                Text(product.name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                    .lineLimit(1)
                
                Text(product.description)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                    .lineLimit(2)
                
                HStack(alignment: .firstTextBaseline) {
                    if let discount = product.discount {
                        Text("$\(String(format: "%.2f", product.price * (1 - discount)))")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.black)
                        
                    Text("$\(String(format: "%.2f", product.price))")
                            .font(.system(size: 12))
                            .strikethrough()
                            .foregroundColor(.gray)
                    } else {
                        Text("$\(String(format: "%.2f", product.price))")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.black)
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 2) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.yellow)
                        Text(String(format: "%.1f", product.rating))
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding(.horizontal, 4)
        }
        .padding(8)
        .background(Color.white)
        .cornerRadius(12)
    }
}

struct ProductDetailView: View {
    let product: Product
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var cartViewModel: CartViewModel
    @State private var selectedColor: String?
    @State private var selectedSize: String?
    @State private var quantity = 1
    @State private var showingReviewSheet = false
    @State private var showingShareSheet = false
    @State private var selectedImageIndex = 0
    
    var body: some View {
            ScrollView {
            VStack(spacing: 0) {
                // Product Image with Navigation Bar
                ZStack(alignment: .top) {
                    if #available(iOS 15.0, *) {
                        AsyncImage(url: URL(string: product.imageURL)) { phase in
                            switch phase {
                            case .empty:
                                ProgressView()
                            case .success(let image):
                                image
                        .resizable()
                                    .aspectRatio(contentMode: .fill)
                            case .failure:
                                Image(systemName: "photo")
                                    .font(.system(size: 100))
                                    .foregroundColor(.gray)
                            @unknown default:
                                EmptyView()
                            }
                        }
                        .frame(height: 400)
                        .frame(maxWidth: .infinity)
                        .clipped()
                    }
                    
                    // Custom Navigation Bar
                    HStack {
                        Button(action: {
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 40, height: 40)
                                .overlay(
                                    Image(systemName: "chevron.left")
                                        .foregroundColor(.black)
                                )
                                .shadow(color: Color.black.opacity(0.1), radius: 5)
                        }
                        
                        Spacer()
                        
                        Button(action: { showingShareSheet = true }) {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 40, height: 40)
                                .overlay(
                                    Image(systemName: "square.and.arrow.up")
                                        .foregroundColor(.black)
                                )
                                .shadow(color: Color.black.opacity(0.1), radius: 5)
                        }
                    }
                    .padding()
                }
                
                VStack(alignment: .leading, spacing: 20) {
                    // Product Info
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(product.name)
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Spacer()
                            
                            Button(action: { showingReviewSheet = true }) {
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                        .foregroundColor(.yellow)
                                Text(String(format: "%.1f", product.rating))
                                        .fontWeight(.semibold)
                                Text("(\(product.reviewCount))")
                                        .foregroundColor(.gray)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(15)
                            }
                        }
                        
                        Text(product.category)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    
                    // Price
                    HStack(alignment: .center) {
                        if let discount = product.discount {
                            VStack(alignment: .leading) {
                                Text("$\(String(format: "%.2f", product.price * (1 - discount)))")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(ColorTheme.primary)
                                
                                Text("$\(String(format: "%.2f", product.price))")
                                    .font(.title3)
                                    .strikethrough()
                                    .foregroundColor(.gray)
                            }
                            
                            Text("\(Int(discount * 100))% OFF")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.red)
                                .cornerRadius(8)
                        } else {
                            Text("$\(String(format: "%.2f", product.price))")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(ColorTheme.primary)
                        }
                    }
                    
                    // Description
                        Text(product.description)
                            .font(.body)
                        .foregroundColor(.gray)
                            .padding(.vertical, 8)
                        
                    // Colors
                    if !product.colors.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Select Color")
                                .font(.headline)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(product.colors, id: \.self) { color in
                                        ColorOption(
                                            color: color,
                                            isSelected: selectedColor == color,
                                            action: { selectedColor = color }
                                        )
                                    }
                                }
                            }
                        }
                    }
                    
                    // Sizes
                    if !product.sizes.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Select Size")
                                .font(.headline)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(product.sizes, id: \.self) { size in
                                        SizeOption(
                                            size: size,
                                            isSelected: selectedSize == size,
                                            action: { selectedSize = size }
                                        )
                                    }
                                }
                            }
                        }
                    }
                    
                    // Quantity
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Quantity")
                            .font(.headline)
                            
                            HStack(spacing: 20) {
                                Button(action: {
                                if quantity > 1 {
                                    quantity -= 1
                                }
                            }) {
                                Image(systemName: "minus")
                                    .font(.title3)
                                    .foregroundColor(quantity > 1 ? .black : .gray)
                                    .frame(width: 44, height: 44)
                                    .background(Color.gray.opacity(0.1))
                                    .cornerRadius(12)
                                }
                                
                                Text("\(quantity)")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .frame(width: 44)
                            
                            Button(action: { quantity += 1 }) {
                                Image(systemName: "plus")
                                    .font(.title3)
                                    .foregroundColor(.black)
                                    .frame(width: 44, height: 44)
                                    .background(Color.gray.opacity(0.1))
                                    .cornerRadius(12)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Add to Cart Button
                    Button(action: {
                        addToCart()
                    }) {
                        HStack {
                            VStack(alignment: .leading) {
                            Text("Total Price")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            Text("$\(String(format: "%.2f", product.price * Double(quantity)))")
                                .font(.title3)
                                .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                            
                            Spacer()
                            
                                Text("Add to Cart")
                                .font(.headline)
                                .foregroundColor(.white)
                            }
                            .padding()
                            .background(
                                LinearGradient(
                                gradient: Gradient(colors: [ColorTheme.primary, ColorTheme.primary.opacity(0.8)]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        .cornerRadius(20)
                    }
                }
                .padding(20)
            }
        }
        .edgesIgnoringSafeArea(.top)
        .navigationBarHidden(true)
        .sheet(isPresented: $showingReviewSheet) {
            ReviewsView(product: product)
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(items: [product.name, product.description])
        }
    }
    
    private func addToCart() {
        // Log the add to cart event
        let eventData: [String: Any] = [
            "productId": product.id.uuidString,
            "productName": product.name,
            "price": product.price,
            "quantity": quantity,
            "color": selectedColor ?? "N/A",
            "size": selectedSize ?? "N/A"
        ]
        
        do {
            // Add to cart logic here
            cartViewModel.addItem(product, quantity: quantity, selectedColor: selectedColor, selectedSize: selectedSize)
            
            // Log success
            Zipy.logMessage("Product added to cart successfully")
            
            // Log custom event
            let jsonData = try JSONSerialization.data(withJSONObject: eventData)
            if let jsonString = String(data: jsonData, encoding: .utf8) {
                Zipy.logMessage("Add to cart event: \(jsonString)")
            }
            
            // Dismiss the detail view
                presentationMode.wrappedValue.dismiss()
        } catch {
            // Log error
            let message = "Failed to add product to cart"
            let error = NSError(
                domain: "com.ecommerce.cart",
                code: 500,
                userInfo: [
                    NSLocalizedDescriptionKey: message,
                    "errorType": "CartError",
                    "severity": "high",
                    "productId": product.id.uuidString
                ]
            )
            Zipy.logError(message, exceptionObj: error)
        }
    }
}

struct ColorOption: View {
    let color: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(color)
                .font(.subheadline)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? ColorTheme.primary : Color.white)
                .foregroundColor(isSelected ? .white : .black)
                .cornerRadius(15)
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(isSelected ? ColorTheme.primary : Color.gray.opacity(0.3), lineWidth: 1)
                )
        }
    }
}

struct SizeOption: View {
    let size: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(size)
                .font(.subheadline)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? ColorTheme.primary : Color.white)
                .foregroundColor(isSelected ? .white : .black)
                .cornerRadius(15)
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(isSelected ? ColorTheme.primary : Color.gray.opacity(0.3), lineWidth: 1)
                )
        }
    }
}

struct ReviewsView: View {
    let product: Product
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Rating & Reviews")) {
                    HStack {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(String(format: "%.1f", product.rating))
                                .font(.system(size: 48, weight: .bold))
                            
                            Text("\(product.reviewCount) ratings")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            ForEach((1...5).reversed(), id: \.self) { rating in
                                HStack(spacing: 8) {
                                    Text("\(rating)")
                                    Image(systemName: "star.fill")
                                        .foregroundColor(.yellow)
                                    ProgressView(value: Double.random(in: 0...1))
                                        .frame(width: 100)
                                }
                            }
                        }
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Reviews")
            .navigationBarItems(trailing: Button("Close") {
                // Handle close
            })
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct CategoryView: View {
    let category: String
    @StateObject private var viewModel = HomeViewModel()
    @State private var selectedProduct: Product?
    
    var body: some View {
        if category == "Sports" {
            SportsView(viewModel: viewModel)
                .onAppear {
                    viewModel.loadProducts()
                }
        } else {
            ProductListView(category: category, viewModel: viewModel)
                .onAppear {
                    viewModel.loadProducts()
                }
        }
    }
}

struct ProductListView: View {
    let category: String
    @ObservedObject var viewModel: HomeViewModel
    @State private var selectedProduct: Product?
    
    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var filteredProducts: [Product] {
        viewModel.products.filter { $0.category == category }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Category Header
                VStack(alignment: .leading, spacing: 8) {
                    Text(category)
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("\(filteredProducts.count) items")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                
                // Network Test Section
                VStack(spacing: 12) {
                    Text("API Test Buttons")
                        .font(.headline)
                    
                    HStack(spacing: 12) {
                        Button("GET Success") {
                            viewModel.performGetSuccess()
                        }
                        .buttonStyle(NetworkButtonStyle(color: .green))
                        
                        Button("GET Fail") {
                            viewModel.performGetFail()
                        }
                        .buttonStyle(NetworkButtonStyle(color: .red))
                    }
                    
                    HStack(spacing: 12) {
                        Button("POST Success") {
                            viewModel.performPostSuccess()
                        }
                        .buttonStyle(NetworkButtonStyle(color: .blue))
                        
                        Button("POST Fail") {
                            viewModel.performPostFail()
                        }
                        .buttonStyle(NetworkButtonStyle(color: .orange))
                    }
                    
                    if !viewModel.networkResponse.isEmpty {
                        Text(viewModel.networkResponse)
                            .font(.caption)
                            .foregroundColor(.gray)
                            .padding(.top, 8)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding()
                .background(Color(UIColor.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal)
                
                // Products Grid
                if filteredProducts.isEmpty {
                    Text("No products found")
                        .foregroundColor(.gray)
                        .padding()
                } else {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(filteredProducts) { product in
                            ProductCard(product: product)
                                .onTapGesture {
                                    selectedProduct = product
                                }
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle(category)
        .sheet(item: $selectedProduct) { product in
            ProductDetailView(product: product)
        }
    }
}

struct SportsView: View {
    @ObservedObject var viewModel: HomeViewModel
    @State private var selectedProduct: Product?
    @State private var selectedSubcategory: String = "All"
    @State private var sortOption: HomeViewModel.SortOption = .featured
    @State private var selectedSubcategoryForDetail: String?
    
    let subcategories = ["All", "Running", "Yoga", "Training", "Team Sports"]
    
    var filteredProducts: [Product] {
        var products = viewModel.products.filter { $0.category == "Sports" }
        
        if selectedSubcategory != "All" {
            products = products.filter { $0.description.localizedCaseInsensitiveContains(selectedSubcategory) }
        }
        
        switch sortOption {
        case .priceLowToHigh:
            products.sort { $0.price < $1.price }
        case .priceHighToLow:
            products.sort { $0.price > $1.price }
        case .highestRated:
            products.sort { $0.rating > $1.rating }
        default:
            break
        }
        
        return products
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Subcategories
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 15) {
                        ForEach(subcategories, id: \.self) { subcategory in
                            if subcategory != "All" {
                                NavigationLink(destination: SubcategoryDetailView(subcategory: subcategory, products: filteredProducts)) {
                                    CategoryButton(
                                        title: subcategory,
                                        isSelected: selectedSubcategory == subcategory,
                                        action: {
                                            selectedSubcategory = subcategory
                                        },
                                        viewModel: viewModel
                                    )
                                }
                            } else {
                                CategoryButton(
                                    title: subcategory,
                                    isSelected: selectedSubcategory == subcategory,
                                    action: {
                                        selectedSubcategory = subcategory
                                    },
                                    viewModel: viewModel
                                )
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 10)
                
                // Sort Options
                HStack {
                    Spacer()
                    Menu {
                        ForEach(HomeViewModel.SortOption.allCases, id: \.self) { option in
                            Button(action: {
                                sortOption = option
                            }) {
                                HStack {
                                    Text(option.rawValue)
                                    if sortOption == option {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        HStack {
                            Image(systemName: "arrow.up.arrow.down")
                            Text(sortOption.rawValue)
                        }
                        .foregroundColor(ColorTheme.primary)
                    }
                }
                .padding(.horizontal)
                
                // Network Test Section
                VStack(spacing: 12) {
                    Text("API Test Buttons")
                        .font(.headline)
                    
                    HStack(spacing: 12) {
                        Button("GET Success") {
                            viewModel.performGetSuccess()
                        }
                        .buttonStyle(NetworkButtonStyle(color: .green))
                        
                        Button("GET Fail") {
                            viewModel.performGetFail()
                        }
                        .buttonStyle(NetworkButtonStyle(color: .red))
                    }
                    
                    HStack(spacing: 12) {
                        Button("POST Success") {
                            viewModel.performPostSuccess()
                        }
                        .buttonStyle(NetworkButtonStyle(color: .blue))
                        
                        Button("POST Fail") {
                            viewModel.performPostFail()
                        }
                        .buttonStyle(NetworkButtonStyle(color: .orange))
                    }
                    
                    if !viewModel.networkResponse.isEmpty {
                        Text(viewModel.networkResponse)
                            .font(.caption)
                            .foregroundColor(.gray)
                            .padding(.top, 8)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding()
                .background(Color(UIColor.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal)
                
                if filteredProducts.isEmpty {
                    Text("No products found")
                        .foregroundColor(.gray)
                        .padding()
                } else {
                    // Featured Items
                    if selectedSubcategory == "All" {
                        VStack(alignment: .leading) {
                            HStack {
                                Text("Featured Items")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                
                                Spacer()
                                
                                NavigationLink(destination: FeaturedItemsView(products: filteredProducts)) {
                                    Text("See All")
                                        .foregroundColor(ColorTheme.primary)
                                }
                            }
                            .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 16) {
                                    ForEach(filteredProducts.prefix(3)) { product in
                                        FeaturedProductCard(product: product)
                                            .onTapGesture {
                                                selectedProduct = product
                                            }
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    
                    // Products Grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        ForEach(filteredProducts) { product in
                            ProductCard(product: product)
                                .onTapGesture {
                                    selectedProduct = product
                                }
                        }
                    }
                    .padding()
                }
            }
        }
        .sheet(item: $selectedProduct) { product in
            ProductDetailView(product: product)
        }
    }
}

struct SubcategoryDetailView: View {
    let subcategory: String
    let products: [Product]
    @State private var selectedProduct: Product?
    @State private var showingFilter = false
    @State private var priceRange: ClosedRange<Double> = 0...1000
    
    var filteredProducts: [Product] {
        products.filter { product in
            product.description.localizedCaseInsensitiveContains(subcategory) &&
            product.price >= priceRange.lowerBound &&
            product.price <= priceRange.upperBound
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Header with filter button
                HStack {
                    Text("\(filteredProducts.count) items")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    Button(action: {
                        showingFilter.toggle()
                    }) {
                        Image(systemName: "slider.horizontal.3")
                            .foregroundColor(ColorTheme.primary)
                    }
                }
                .padding()
                
                // Products Grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                    ForEach(filteredProducts) { product in
                        ProductCard(product: product)
                            .onTapGesture {
                                selectedProduct = product
                            }
                    }
                }
                .padding()
            }
        }
        .navigationTitle(subcategory)
        .sheet(item: $selectedProduct) { product in
            ProductDetailView(product: product)
        }
        .sheet(isPresented: $showingFilter) {
            FilterView(priceRange: $priceRange)
        }
    }
}

struct FilterView: View {
    @Binding var priceRange: ClosedRange<Double>
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Filter by Price")
                    .font(.headline)
                
                // Example slider for the lower bound
                Text("Min: \(Int(priceRange.lowerBound))")
                Slider(value: Binding(
                    get: { priceRange.lowerBound },
                    set: { priceRange = $0...priceRange.upperBound }
                ), in: 0...priceRange.upperBound)
                
                // Example slider for the upper bound
                Text("Max: \(Int(priceRange.upperBound))")
                Slider(value: Binding(
                    get: { priceRange.upperBound },
                    set: { priceRange = priceRange.lowerBound...$0 }
                ), in: priceRange.lowerBound...1000)
                
                Spacer()
            }
            .padding()
            .navigationBarTitle("Filters", displayMode: .inline)
            .navigationBarItems(trailing: Button("Done") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
}


struct FeaturedItemsView: View {
    let products: [Product]
    @State private var selectedProduct: Product?
    
    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible())], spacing: 16) {
                ForEach(products) { product in
                    FeaturedProductCard(product: product)
                        .frame(maxWidth: .infinity)
                        .onTapGesture {
                            selectedProduct = product
                        }
                }
            }
            .padding()
        }
        .navigationTitle("Featured Items")
        .sheet(item: $selectedProduct) { product in
            ProductDetailView(product: product)
        }
    }
}

struct FeaturedProductCard: View {
    let product: Product
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Product Image
            ZStack {
                Color.gray.opacity(0.1)
                Image(systemName: "photo.fill")
                    .font(.system(size: 40))
                    .foregroundColor(ColorTheme.textSecondary)
            }
            .frame(width: 200, height: 200)
            .cornerRadius(15)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(product.name)
                    .font(.headline)
                    .lineLimit(2)
                
                Text("$\(String(format: "%.2f", product.price))")
                    .font(.subheadline)
                    .foregroundColor(ColorTheme.primary)
                
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(ColorTheme.accent)
                    Text(String(format: "%.1f", product.rating))
                        .font(.caption)
                    Text("(\(product.reviewCount))")
                        .font(.caption)
                        .foregroundColor(ColorTheme.textSecondary)
                }
            }
            .padding(.horizontal, 8)
        }
        .frame(width: 200)
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 5)
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
    }
} 

