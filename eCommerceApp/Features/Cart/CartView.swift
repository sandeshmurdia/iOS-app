import SwiftUI
import ZipyiOS

// MARK: - Cart Models

struct CartItem: Identifiable {
    let id = UUID()
    let product: Product
    var quantity: Int
    var selectedColor: String?      // Added optional property for selected color
    var selectedSize: String?       // Added optional property for selected size
}

class CartViewModel: ObservableObject {
    @Published var items: [CartItem] = []
    @Published var showAddedToCartFeedback = false
    
    // Computed properties for order summary
    var subtotal: Double {
        items.reduce(0) { $0 + ($1.product.price * Double($1.quantity)) }
    }
    
    var shippingCost: Double {
        // For example, a flat $5 shipping fee if subtotal > 0.
        return subtotal > 0 ? 5.0 : 0.0
    }
    
    var tax: Double {
        // For example, a 10% tax on the subtotal.
        return subtotal * 0.10
    }
    
    var total: Double {
        subtotal + shippingCost + tax
    }
    
    // Modified addItem method to accept optional color and size
    func addItem(_ product: Product, quantity: Int = 1, selectedColor: String? = nil, selectedSize: String? = nil) {
        if let index = items.firstIndex(where: {
            $0.product.id == product.id &&
            $0.selectedColor == selectedColor &&
            $0.selectedSize == selectedSize
        }) {
            items[index].quantity += quantity
        } else {
            items.append(CartItem(product: product, quantity: quantity, selectedColor: selectedColor, selectedSize: selectedSize))
        }
        
        // Show feedback
        showAddedToCartFeedback = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.showAddedToCartFeedback = false
        }
    }
    
    func removeItem(_ item: CartItem) {
        items.removeAll { $0.id == item.id }
    }
    
    func updateQuantity(for item: CartItem, quantity: Int) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            if quantity > 0 {
                items[index].quantity = quantity
            } else {
                items.remove(at: index)
            }
        }
    }
}

// MARK: - Cart Views

struct CartView: View {
    @EnvironmentObject private var viewModel: CartViewModel
    @State private var showingCheckout = false
    @State private var showingAddedFeedback = false
    
    var body: some View {
        NavigationView {
            Group {
                if viewModel.items.isEmpty {
                    EmptyCartView()
                } else {
                    CartListView(viewModel: viewModel, showingCheckout: $showingCheckout)
                }
            }
            .navigationTitle("Shopping Cart")
            .sheet(isPresented: $showingCheckout) {
                CheckoutView(total: viewModel.total)
            }
            .overlay(
                ToastView(message: "Added to Cart", isShowing: $showingAddedFeedback)
                    .animation(.easeInOut)
            )
        }
    }
}

struct CartListView: View {
    @ObservedObject var viewModel: CartViewModel
    @Binding var showingCheckout: Bool
    
    var body: some View {
        VStack {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.items) { item in
                        CartItemRow(item: item, viewModel: viewModel)
                    }
                }
                .padding()
            }
            
            CartSummaryView(viewModel: viewModel, showingCheckout: $showingCheckout)
        }
        .background(Color(UIColor.systemGray6))
    }
}

struct CartItemRow: View {
    let item: CartItem
    @ObservedObject var viewModel: CartViewModel
    
    var body: some View {
        HStack(spacing: 16) {
            // Product Image
            if #available(iOS 15.0, *) {
                AsyncImage(url: URL(string: item.product.imageURL)) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    case .failure:
                        Image(systemName: "photo")
                            .font(.title)
                            .foregroundColor(.gray)
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                // Fallback on earlier versions
            }
            
            // Product Details
            VStack(alignment: .leading, spacing: 4) {
                Text(item.product.name)
                    .font(.headline)
                
                // Only display color and size if available
                if let color = item.selectedColor {
                    Text("Color: \(color)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                if let size = item.selectedSize {
                    Text("Size: \(size)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                HStack {
                    Text("$\(String(format: "%.2f", item.product.price))")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                    
                    Spacer()
                    
                    // Quantity Stepper
                    HStack(spacing: 12) {
                        Button(action: {
                            if item.quantity > 1 {
                                viewModel.updateQuantity(for: item, quantity: item.quantity - 1)
                            }
                        }) {
                            Image(systemName: "minus.circle.fill")
                                .foregroundColor(item.quantity > 1 ? .blue : .gray)
                        }
                        
                        Text("\(item.quantity)")
                            .font(.subheadline)
                            .frame(width: 30)
                        
                        Button(action: {
                            viewModel.updateQuantity(for: item, quantity: item.quantity + 1)
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
            
            // Delete Button
            Button(action: {
                withAnimation {
                    viewModel.removeItem(item)
                }
            }) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 2)
    }
}

struct CartSummaryView: View {
    @ObservedObject var viewModel: CartViewModel
    @Binding var showingCheckout: Bool
    
    var body: some View {
        VStack(spacing: 16) {
            // Summary Details
            VStack(spacing: 12) {
                HStack {
                    Text("Subtotal")
                        .foregroundColor(.gray)
                    Spacer()
                    Text("$\(String(format: "%.2f", viewModel.subtotal))")
                }
                
                HStack {
                    Text("Shipping")
                        .foregroundColor(.gray)
                    Spacer()
                    Text("$\(String(format: "%.2f", viewModel.shippingCost))")
                }
                
                HStack {
                    Text("Tax")
                        .foregroundColor(.gray)
                    Spacer()
                    Text("$\(String(format: "%.2f", viewModel.tax))")
                }
                
                Divider()
                
                HStack {
                    Text("Total")
                        .fontWeight(.semibold)
                    Spacer()
                    Text("$\(String(format: "%.2f", viewModel.total))")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
            
            // Checkout Button
            Button(action: {
                showingCheckout = true
            }) {
                Text("Proceed to Checkout")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.blue)
                    .cornerRadius(12)
            }
        }
        .padding()
        .background(Color.white)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: -5)
    }
}

struct EmptyCartView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "cart.badge.minus")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("Your cart is empty")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Browse our products and add items to your cart")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            NavigationLink(destination: HomeView()) {
                Text("Start Shopping")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(width: 200, height: 50)
                    .background(Color.blue)
                    .cornerRadius(12)
            }
        }
    }
}

struct CheckoutView: View {
    let total: Double
    @Environment(\.presentationMode) var presentationMode
    @State private var paymentMethod = "Credit Card"
    @State private var cardNumber = ""
    @State private var expiryDate = ""
    @State private var cvv = ""
    @State private var name = ""
    @State private var address = ""
    @State private var isProcessing = false
    @State private var showingSuccess = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Payment Method Selection
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Payment Method")
                            .font(.headline)
                        
                        HStack(spacing: 16) {
                            PaymentMethodButton(
                                title: "Credit Card",
                                icon: "creditcard",
                                isSelected: paymentMethod == "Credit Card",
                                action: { paymentMethod = "Credit Card" }
                            )
                            
                            PaymentMethodButton(
                                title: "Apple Pay",
                                icon: "apple.logo",
                                isSelected: paymentMethod == "Apple Pay",
                                action: { paymentMethod = "Apple Pay" }
                            )
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    
                    // Card Details
                    if paymentMethod == "Credit Card" {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Card Details")
                                .font(.headline)
                            
                            CheckoutTextField(
                                text: $cardNumber,
                                placeholder: "Card Number",
                                icon: "creditcard"
                            )
                            
                            HStack(spacing: 12) {
                                CheckoutTextField(
                                    text: $expiryDate,
                                    placeholder: "MM/YY",
                                    icon: "calendar"
                                )
                                
                                CheckoutTextField(
                                    text: $cvv,
                                    placeholder: "CVV",
                                    icon: "lock"
                                )
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                    
                    // Shipping Details
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Shipping Details")
                            .font(.headline)
                        
                        CheckoutTextField(
                            text: $name,
                            placeholder: "Full Name",
                            icon: "person"
                        )
                        
                        CheckoutTextField(
                            text: $address,
                            placeholder: "Shipping Address",
                            icon: "house"
                        )
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    
                    // Order Summary
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Order Summary")
                            .font(.headline)
                        
                        HStack {
                            Text("Total Amount")
                                .foregroundColor(.gray)
                            Spacer()
                            Text("$\(String(format: "%.2f", total))")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(.blue)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                }
                .padding()
            }
            .background(Color(UIColor.systemGray6))
            .navigationTitle("Checkout")
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button(action: processPayment) {
                    if isProcessing {
                        ProgressView()
                    } else {
                        Text("Pay")
                            .fontWeight(.semibold)
                    }
                }
                .disabled(isProcessing)
            )
            .alert(isPresented: $showingSuccess) {
                Alert(
                    title: Text("Success"),
                    message: Text("Your order has been placed successfully!"),
                    dismissButton: .default(Text("OK")) {
                        presentationMode.wrappedValue.dismiss()
                    }
                )
            }
        }
    }
    
    private func processPayment() {
        isProcessing = true
        
        // Simulate payment processing
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isProcessing = false
            showingSuccess = true
            
            // Log successful payment
            let paymentInfo: [String: Any] = [
                "amount": total,
                "paymentMethod": paymentMethod,
                "timestamp": Date().timeIntervalSince1970
            ]
            
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: paymentInfo)
                if let jsonString = String(data: jsonData, encoding: .utf8) {
                    Zipy.logMessage("Payment successful: \(jsonString)")
                }
            } catch {
                Zipy.logError("Failed to log payment info", exceptionObj: error)
            }
        }
    }
}

struct PaymentMethodButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                Text(title)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(isSelected ? Color.blue.opacity(0.1) : Color.white)
            .foregroundColor(isSelected ? .blue : .primary)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.blue : Color.gray.opacity(0.3), lineWidth: 1)
            )
        }
    }
}

struct CheckoutTextField: View {
    @Binding var text: String
    let placeholder: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.gray)
                .frame(width: 24)
            
            TextField(placeholder, text: $text)
                .autocapitalization(.none)
        }
        .padding()
        .background(Color(UIColor.systemGray6))
        .cornerRadius(8)
    }
}

struct ToastView: View {
    let message: String
    @Binding var isShowing: Bool
    
    var body: some View {
        if isShowing {
            VStack {
                Spacer()
                Text(message)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.green)
                    .cornerRadius(10)
                    .padding(.bottom, 20)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            isShowing = false
                        }
                    }
            }
        }
    }
}

struct CartView_Previews: PreviewProvider {
    static var previews: some View {
        CartView()
            .environmentObject(CartViewModel())
    }
}
