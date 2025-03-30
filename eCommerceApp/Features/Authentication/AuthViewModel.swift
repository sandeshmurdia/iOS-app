import Foundation
import Combine
import ZipyiOS

class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var email = ""
    @Published var firstName = ""
    @Published var lastName = ""
    @Published var customerName = ""
    @Published var productName = ""
    @Published var password = ""
    @Published var errorMessage: String?
    @Published var isLoading = false
    
    private var cancellables = Set<AnyCancellable>()
    
    func login() {
        isLoading = true
        errorMessage = nil
        
        // Simulate API call with a delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self = self else { return }
            
            // Accept any non-empty email and password
            if !self.email.isEmpty && !self.password.isEmpty {
                self.isAuthenticated = true
                
                // Call Zipy.identify with user info
                let userInfo: [String: Any] = [
                    "email": self.email,
                    "firstName": self.firstName,
                    "lastName": self.lastName,
                    "customerName": self.customerName,
                    "product": self.productName.isEmpty ? UUID().uuidString : self.productName
                ]
                
                // Log successful login
                Zipy.logMessage("User logged in successfully")
                
                // Call Zipy.identify with the user's email as external ID
                Task {
                    await Zipy.identify(externalUUId: self.email, userInfo: userInfo)
                }
            } else {
                self.errorMessage = "Please enter both email and password"
                
                // Log error
                let message = "Login failed: Missing email or password"
                let error = NSError(
                    domain: "com.ecommerce.auth",
                    code: 400,
                    userInfo: [
                        NSLocalizedDescriptionKey: message,
                        "errorType": "ValidationError",
                        "severity": "high"
                    ]
                )
                Zipy.logError(message, exceptionObj: error)
            }
            
            self.isLoading = false
        }
    }
    
    func logout() {
        // Call Zipy.anonymize before logging out
        Task {
            await Zipy.anonymize()
        }
        
    
        
        // Log the logout event
        Zipy.logMessage("User logged out successfully")
        
        isAuthenticated = false
        email = ""
        firstName = ""
        lastName = ""
        customerName = ""
        productName = ""
        password = ""
    }
} 
