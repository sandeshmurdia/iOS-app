import SwiftUI
//import ZipyiOS

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var isAnimating = false
    @State private var showPassword = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 25) {
                    // Logo and Welcome Text
                    VStack(spacing: 15) {
                        Image(systemName: "bag.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                            .scaleEffect(isAnimating ? 1.1 : 1.0)
                            .animation(
                                Animation.easeInOut(duration: 1.0).repeatForever(autoreverses: true),
                                value: isAnimating
                            )
                        
                        Text("Welcome Back!")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.black)
                        
                        Text("Sign in to continue")
                            .font(.body)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 40)
                    
                    // Login Form
                    VStack(spacing: 16) {
                        // Email Field
                        LoginTextField(
                            text: $authViewModel.email,
                            placeholder: "Email",
                            icon: "envelope.fill"
                        )
                        
                        // First Name Field
                        LoginTextField(
                            text: $authViewModel.firstName,
                            placeholder: "First Name",
                            icon: "person.fill"
                        )
                        
                        // Last Name Field
                        LoginTextField(
                            text: $authViewModel.lastName,
                            placeholder: "Last Name",
                            icon: "person.fill"
                        )
                        
                        // Customer Name Field
                        LoginTextField(
                            text: $authViewModel.customerName,
                            placeholder: "Customer Name",
                            icon: "building.2.fill"
                        )
                        
                        // Product Name Field
                        LoginTextField(
                            text: $authViewModel.productName,
                            placeholder: "Product Name",
                            icon: "cube.fill"
                        )
                        
                        // Password Field
                        HStack {
                            if showPassword {
                                LoginTextField(
                                    text: $authViewModel.password,
                                    placeholder: "Password",
                                    icon: "lock.fill"
                                )
                            } else {
                                LoginSecureField(
                                    text: $authViewModel.password,
                                    placeholder: "Password",
                                    icon: "lock.fill"
                                )
                            }
                            
                            Button(action: {
                                showPassword.toggle()
                            }) {
                                Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                    .foregroundColor(.gray)
                            }
                            .padding(.trailing, 8)
                        }
                        
                        // Sign In Button
                        Button(action: {
                            withAnimation {
                                authViewModel.login()
                            }
                        }) {
                            if authViewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle())
                            } else {
                                Text("Sign In")
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(Color.blue)
                                    .cornerRadius(12)
                            }
                        }
                        .disabled(authViewModel.isLoading)
                        
                        if let error = authViewModel.errorMessage {
                            Text(error)
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Social Login Options
                    VStack(spacing: 16) {
                        Text("Or continue with")
                            .foregroundColor(.gray)
                        
                        HStack(spacing: 20) {
                            SocialLoginButton(image: "apple.logo", color: .black)
                            SocialLoginButton(image: "g.circle.fill", color: .red)
                            SocialLoginButton(image: "f.circle.fill", color: .blue)
                        }
                    }
                    .padding(.top, 20)
                    
                    // Sign Up Option
                    HStack(spacing: 4) {
                        Text("Don't have an account?")
                            .foregroundColor(.gray)
                        Button(action: {}) {
                            Text("Sign Up")
                                .fontWeight(.semibold)
                                .foregroundColor(.blue)
                        }
                    }
                    .padding(.top, 20)
                }
            }
            .background(Color.white)
        }
        .onAppear {
            isAnimating = true
        }
    }
}

struct LoginTextField: View {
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
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding()
        .background(Color(UIColor.systemGray6))
        .cornerRadius(12)
    }
}

struct LoginSecureField: View {
    @Binding var text: String
    let placeholder: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.gray)
                .frame(width: 24)
            
            SecureField(placeholder, text: $text)
                .autocapitalization(.none)
        }
        .padding()
        .background(Color(UIColor.systemGray6))
        .cornerRadius(12)
    }
}

struct SocialLoginButton: View {
    let image: String
    let color: Color
    
    var body: some View {
        Button(action: {}) {
            Image(systemName: image)
                .font(.title2)
                .foregroundColor(.white)
                .frame(width: 44, height: 44)
                .background(color)
                .clipShape(Circle())
        }
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
            .environmentObject(AuthViewModel())
    }
} 
