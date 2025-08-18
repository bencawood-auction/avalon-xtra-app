import SwiftUI
import Firebase
import FirebaseAuth
import KeychainAccess

struct ContentView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var accountCreated = false

    var body: some View {
        NavigationStack {
            VStack {
                if accountCreated {
                    Homebar()
                } else {
                    loginView
                }
            }
            .padding()
            .navigationBarHidden(true)
        }
    }

    private var loginView: some View {
        VStack {
            Image("Avalon Xtra Logo")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 300, height: 200)
                .padding()

            TextField("Email", text: $email)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()

            SecureField("Password", text: $password)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()

            NavigationLink(destination: ForgotPasswordView()) {
                Text("Forgot password? Click here")
            }
            .padding()

            Button(action: {
                login()
            }) {
                Text("Login Now")
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding()

            NavigationLink(destination: CreateAccountView(accountCreated: $accountCreated)) {
                Text("Create Account")
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding()

            VStack {
                Text("Xtra Deals")
                    .font(.title3)
                    .fontWeight(.bold)
                    .padding(.bottom, 5)
                Text("Check In From Anywhere")
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .background(Color.blue.opacity(0.2))
            .cornerRadius(10)
            .padding()
        }
    }

    private func login() {
        guard let savedUser = KeychainManager.shared.getUser() else {
            print("No user found")
            return
        }

        if savedUser.email == email && savedUser.password == password {
            accountCreated = true
        } else {
            print("Invalid credentials")
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

struct User: Codable {
    var email: String
    var password: String
}

class KeychainManager {
    static let shared = KeychainManager()
    private let keychain = Keychain(service: "com.yourapp.service")

    private enum Keys {
        static let email = "email"
        static let password = "password"
    }

    func saveUser(email: String, password: String) {
        keychain[Keys.email] = email
        keychain[Keys.password] = password
    }

    func getUser() -> User? {
        guard let email = keychain[Keys.email], let password = keychain[Keys.password] else {
            return nil
        }
        return User(email: email, password: password)
    }

    func clearUser() {
        try? keychain.remove(Keys.email)
        try? keychain.remove(Keys.password)
    }
}

struct ForgotPasswordView: View {
    @State private var email = ""
    @State private var showConfirmation = false

    var body: some View {
        VStack {
            Text("Forgot Password")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.bottom, 20)

            TextField("Email Address", text: $email)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()

            Button(action: {
                self.showConfirmation = true
            }) {
                Text("Send Reset Link")
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding()

            if showConfirmation {
                Text("A reset link has been sent to your email.")
                    .foregroundColor(.green)
                    .padding()
            }
        }
        .padding()
        .navigationTitle("Forgot Password")
    }
}

struct ForgotPasswordView_Previews: PreviewProvider {
    static var previews: some View {
        ForgotPasswordView()
    }
}

struct CreateAccountView: View {
    @Binding var accountCreated: Bool
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var mobileNumber = ""
    @State private var zipCode = ""
    @State private var password = ""
    @State private var verifyByEmail = true
    @State private var navigateToVerification = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack {
                    Text("Create your account")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .padding(.bottom, 20)

                    TextField("First Name", text: $firstName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding()

                    TextField("Last Name", text: $lastName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding()

                    TextField("Email Id", text: $email)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding()

                    TextField("Enter 10 digit mobile number", text: $mobileNumber)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding()

                    TextField("Zip Code", text: $zipCode)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding()

                    SecureField("Password (minimum 6 characters)", text: $password)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding()

                    HStack {
                        Text("Verify with")
                        Toggle(isOn: $verifyByEmail) {
                            Text(verifyByEmail ? "Email" : "Mobile")
                        }
                        .toggleStyle(SwitchToggleStyle(tint: .blue))
                    }
                    .padding()

                    Button(action: {
                        createAccount()
                    }) {
                        Text("Create Account")
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    .padding()
                }
                .padding()
                .navigationDestination(isPresented: $navigateToVerification) {
                    VerificationCodeView(accountCreated: $accountCreated)
                }
            }
            .navigationTitle("Create Account")
        }
    }

    private func createAccount() {
        Auth.auth().createUser(withEmail: email, password: password) { authResult, error in
            if let error = error {
                print("Failed to create account: \(error.localizedDescription)")
                return
            }

            // Send email verification
            Auth.auth().currentUser?.sendEmailVerification { error in
                if let error = error {
                    print("Failed to send verification email: \(error.localizedDescription)")
                    return
                }

                // Navigate to the verification code view
                self.navigateToVerification = true
            }
        }
    }
}

struct CreateAccountView_Previews: PreviewProvider {
    static var previews: some View {
        CreateAccountView(accountCreated: .constant(false))
    }
}

struct VerificationCodeView: View {
    @Binding var accountCreated: Bool
    @State private var verificationInProgress = false
    @State private var verificationMessage = ""

    var body: some View {
        VStack {
            Text("Enter Verification Code")
                .font(.largeTitle)
                .multilineTextAlignment(.center)
                .fontWeight(.bold)
                .padding(.bottom, 20)

            Button(action: {
                checkEmailVerification()
            }) {
                Text("Verify Email")
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding()

            if verificationInProgress {
                ProgressView()
            }

            Text(verificationMessage)
                .padding()
        }
        .padding()
        .navigationTitle("Verify Account")
    }

    private func checkEmailVerification() {
        verificationInProgress = true
        Auth.auth().currentUser?.reload { error in
            if let error = error {
                verificationMessage = "Failed to verify email: \(error.localizedDescription)"
                verificationInProgress = false
                return
            }

            if Auth.auth().currentUser?.isEmailVerified == true {
                verificationMessage = "Email verified successfully!"
                accountCreated = true
            } else {
                verificationMessage = "Email not verified. Please check your email and try again."
            }
            verificationInProgress = false
        }
    }
}

struct VerificationCodeView_Previews: PreviewProvider {
    static var previews: some View {
        VerificationCodeView(accountCreated: .constant(false))
    }
}

struct MembershipView: View {
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        VStack(alignment: .center, spacing: 16) {
            Text("Memberships Types")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.black)
                .padding(.top, 20)

            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .center, spacing: 10) {
                    Text("Free")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .padding()

                    Text("Check-in 4 hours\nbefore open")
                        .multilineTextAlignment(.center)
                        .padding()

                    Text("Must be at the\nstore to check-in")
                        .multilineTextAlignment(.center)
                        .padding()

                    Text("Get in before non\npass holders")
                        .multilineTextAlignment(.center)
                        .padding()
                }
                .padding()
                .background(Color.white)
                .cornerRadius(10)
                .shadow(radius: 5)

                VStack(alignment: .center, spacing: 10) {
                    Text("Gold")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .padding()

                    Text("Check-in 16 hours\nbefore open")
                        .multilineTextAlignment(.center)
                        .padding()

                    Text("Check-in from\nanywhere")
                        .multilineTextAlignment(.center)
                        .padding()
                        .padding()

                    Text("Higher line numbers")
                        .multilineTextAlignment(.center)
                        .padding()
                }
                .padding()
                .background(Color.blue)
                .cornerRadius(10)
                .shadow(radius: 5)
            }
            .padding(.horizontal)

            Spacer()
        }
        .padding()
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Memberships")
    }
}

struct MembershipView_Previews: PreviewProvider {
    static var previews: some View {
        MembershipView()
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.presentationMode) var presentationMode

    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        var parent: ImagePicker

        init(parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage
            }
            parent.presentationMode.wrappedValue.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator

        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            picker.sourceType = .camera
        } else {
            picker.sourceType = .photoLibrary
        }

        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
}

struct SettingsView: View {
    @Binding var userImage: UIImage?
    @State private var showingImagePicker = false
    @State private var inputImage: UIImage?

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Account")) {
                    Button(action: {
                        self.showingImagePicker = true
                    }) {
                        HStack {
                            Text("Select Profile Photo")
                            Spacer()
                            if let userImage = userImage {
                                Image(uiImage: userImage)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 50, height: 50)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(Color.blue, lineWidth: 2))
                            } else {
                                Image(systemName: "person.crop.circle.fill")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 50, height: 50)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .sheet(isPresented: $showingImagePicker, onDismiss: loadImage) {
                        ImagePicker(image: self.$inputImage)
                    }

                    NavigationLink(destination: Text("Profile Settings")) {
                        Text("Profile")
                    }
                    NavigationLink(destination: Text("Password Settings")) {
                        Text("Password")
                    }
                }

                Section(header: Text("Preferences")) {
                    Toggle(isOn: .constant(true)) {
                        Text("Enable Notifications")
                    }
                    Toggle(isOn: .constant(true)) {
                        Text("Enable Location Services")
                    }
                }

                Section {
                    Button(action: {
                        // Log out action
                    }) {
                        Text("Log Out")
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }

    func loadImage() {
        guard let inputImage = inputImage else { return }
        userImage = inputImage
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView(userImage: .constant(nil))
    }
}

struct HomeView: View {
    @State private var customerName = "John Doe"
    @State private var deals = [
        Deal(name: "Deal 1", image: "deal1"),
        Deal(name: "Deal 2", image: "deal2")
    ]
    @State private var userImage: UIImage?

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    Text("Welcome, \(customerName)")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .padding(.top, 40)

                    Text("Deals of the Day")
                        .font(.headline)
                        .padding(.top, 20)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 20) {
                            ForEach(deals) { deal in
                                VStack {
                                    Image(deal.image)
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(width: 150, height: 150)
                                        .cornerRadius(10)
                                    Text(deal.name)
                                        .font(.caption)
                                }
                                .padding()
                                .background(Color.blue.opacity(0.2))
                                .cornerRadius(10)
                            }
                        }
                        .padding(.horizontal)
                    }

                    NavigationLink(destination: CheckInView(userImage: userImage)) {
                        VStack {
                            Image(systemName: "checkmark.circle.fill")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 50, height: 50)
                            Text("Check In for a Line Pass")
                        }
                        .padding()
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(10)
                    }
                    .padding(.top, 20)

                    NavigationLink(destination: StoreLocatorView()) {
                        VStack {
                            Image(systemName: "location.fill")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 50, height: 50)
                            Text("Find Your Nearest Store")
                        }
                        .padding()
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(10)
                    }

                    Spacer()
                }
                .padding()
                .navigationTitle("Home")
            }
            .navigationBarItems(trailing: NavigationLink(destination: SettingsView(userImage: $userImage)) {
                Image(systemName: "gearshape.fill")
            })
        }
    }
}

struct Deal: Identifiable {
    let id = UUID()
    let name: String
    let image: String
}

struct StoreLocatorView: View {
    var body: some View {
        Text("Store Locator Page")
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
    }
}

struct CheckInView: View {
    var userImage: UIImage?
    @State private var selectedLocation: String = ""
    @State private var showTicketView = false

    let locations = ["Store 1", "Store 2", "Store 3"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Check In for a Line Pass")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top, 40)

                Text("Select a location to check in:")
                    .font(.headline)
                    .padding(.top, 20)

                Picker("Select a Location", selection: $selectedLocation) {
                    ForEach(locations, id: \.self) { location in
                        Text(location)
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .padding(.horizontal)

                Button(action: {
                    showTicketView = true
                }) {
                    Text("Confirm Check In")
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding(.horizontal)
                .navigationDestination(isPresented: $showTicketView) {
                    TicketView(location: selectedLocation, lineNumber: Int.random(in: 1...100), userImage: userImage)
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Check In")
        }
    }
}


struct TicketView: View {
    var location: String
    var lineNumber: Int
    var userImage: UIImage?

    var body: some View {
        VStack(spacing: 20) {
            Text("Your Line Ticket")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.top, 40)

            if let uiImage = userImage {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 150, height: 150)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.blue, lineWidth: 4))
                    .shadow(radius: 10)
            } else {
                Image(systemName: "person.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 150, height: 150)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.blue, lineWidth: 4))
                    .shadow(radius: 10)
            }

            Text("Location: \(location)")
                .font(.title2)
                .padding(.top, 20)

            Text("Line Number: \(lineNumber)")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.blue)
                .padding(.top, 10)

            Spacer()
        }
        .padding()
        .navigationTitle("Ticket")
    }
}

struct TicketView_Previews: PreviewProvider {
    static var previews: some View {
        TicketView(location: "Store 1", lineNumber: 42, userImage: UIImage(systemName: "person.fill"))
    }
}

struct InventoryScanningView: View {
    @State private var scannedCode = ""
    @State private var showingScanner = false
    @State private var inventoryItems: [InventoryItem] = []
    @State private var showingManualEntry = false
    @State private var manualItemName = ""
    @State private var manualQuantity = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Inventory Scanner")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top, 20)
                
                VStack(spacing: 15) {
                    Button(action: {
                        showingScanner = true
                    }) {
                        HStack {
                            Image(systemName: "barcode.viewfinder")
                                .font(.title2)
                            Text("Scan Barcode")
                                .font(.headline)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    
                    Button(action: {
                        showingManualEntry = true
                    }) {
                        HStack {
                            Image(systemName: "plus.circle")
                                .font(.title2)
                            Text("Manual Entry")
                                .font(.headline)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal)
                
                if !inventoryItems.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Scanned Items")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        List {
                            ForEach(inventoryItems) { item in
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(item.name)
                                            .font(.headline)
                                        Text("Code: \(item.code)")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
                                    Spacer()
                                    Text("Qty: \(item.quantity)")
                                        .font(.subheadline)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.blue.opacity(0.2))
                                        .cornerRadius(8)
                                }
                                .padding(.vertical, 4)
                            }
                            .onDelete(perform: deleteItem)
                        }
                    }
                } else {
                    VStack {
                        Image(systemName: "cube.box")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("No items scanned yet")
                            .font(.headline)
                            .foregroundColor(.gray)
                        Text("Scan a barcode or add items manually")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 40)
                }
                
                Spacer()
            }
            .navigationTitle("Inventory")
            .sheet(isPresented: $showingScanner) {
                BarcodeScannerView(scannedCode: $scannedCode, onCodeScanned: addScannedItem)
            }
            .sheet(isPresented: $showingManualEntry) {
                ManualEntryView(
                    itemName: $manualItemName,
                    quantity: $manualQuantity,
                    onSave: addManualItem,
                    onCancel: { showingManualEntry = false }
                )
            }
        }
    }
    
    private func addScannedItem() {
        let newItem = InventoryItem(
            name: "Item \(scannedCode)",
            code: scannedCode,
            quantity: 1
        )
        inventoryItems.append(newItem)
        showingScanner = false
    }
    
    private func addManualItem() {
        guard !manualItemName.isEmpty else { return }
        let quantity = Int(manualQuantity) ?? 1
        let newItem = InventoryItem(
            name: manualItemName,
            code: "MANUAL-\(UUID().uuidString.prefix(8))",
            quantity: quantity
        )
        inventoryItems.append(newItem)
        manualItemName = ""
        manualQuantity = ""
        showingManualEntry = false
    }
    
    private func deleteItem(at offsets: IndexSet) {
        inventoryItems.remove(atOffsets: offsets)
    }
}

struct InventoryItem: Identifiable {
    let id = UUID()
    let name: String
    let code: String
    let quantity: Int
}

struct BarcodeScannerView: View {
    @Binding var scannedCode: String
    let onCodeScanned: () -> Void
    @Environment(\.presentationMode) var presentationMode
    @State private var simulatedCode = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Text("Barcode Scanner")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                VStack {
                    Image(systemName: "viewfinder")
                        .font(.system(size: 100))
                        .foregroundColor(.blue)
                    
                    Text("Position barcode within the frame")
                        .font(.headline)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.gray)
                }
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.blue, lineWidth: 3)
                )
                
                VStack(spacing: 15) {
                    Text("For demo purposes:")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    TextField("Enter barcode manually", text: $simulatedCode)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding(.horizontal)
                    
                    Button("Simulate Scan") {
                        if !simulatedCode.isEmpty {
                            scannedCode = simulatedCode
                            onCodeScanned()
                        }
                    }
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Scanner")
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
    }
}

struct ManualEntryView: View {
    @Binding var itemName: String
    @Binding var quantity: String
    let onSave: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Add Item Manually")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top, 20)
                
                VStack(spacing: 15) {
                    TextField("Item Name", text: $itemName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    TextField("Quantity", text: $quantity)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.numberPad)
                }
                .padding(.horizontal)
                
                Button("Add Item") {
                    onSave()
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(itemName.isEmpty ? Color.gray : Color.green)
                .foregroundColor(.white)
                .cornerRadius(10)
                .disabled(itemName.isEmpty)
                .padding(.horizontal)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Manual Entry")
            .navigationBarItems(
                leading: Button("Cancel") {
                    onCancel()
                }
            )
        }
    }
}

struct InventoryScanningView_Previews: PreviewProvider {
    static var previews: some View {
        InventoryScanningView()
    }
}

struct Homebar: View {
    @State private var userImage: UIImage?

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Image(systemName: "house")
                    Text("Home")
                }
            MembershipView()
                .tabItem {
                    Image(systemName: "person.2")
                    Text("Memberships")
                }
            InventoryScanningView()
                .tabItem {
                    Image(systemName: "barcode.viewfinder")
                    Text("Inventory")
                }
            TicketView(location: "Store 1", lineNumber: 42, userImage: userImage)
                .tabItem {
                    Image(systemName: "ticket.fill")
                    Text("Ticket")
                }
            SettingsView(userImage: $userImage)
                .tabItem {
                    Image(systemName: "gear")
                    Text("Settings")
                }
        }
    }
}

struct Homebar_Previews: PreviewProvider {
    static var previews: some View {
        Homebar()
    }
}
