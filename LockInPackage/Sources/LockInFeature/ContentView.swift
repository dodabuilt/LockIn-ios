import SwiftUI

/// Root view: shows Sign-In or the main tab bar based on auth state.
public struct ContentView: View {
    @State private var authService = AuthService()
    @State private var authViewModel: AuthViewModel?
    @State private var commitmentVM: CommitmentViewModel?
    @State private var sessionVM: SessionViewModel?
    @State private var notificationService = NotificationService()
    @State private var userName: String = "there"
    @State private var userEmail: String?
    @State private var isReady = false

    public init() {}

    public var body: some View {
        Group {
            if !isReady {
                splashView
            } else if let authVM = authViewModel, !authVM.isAuthenticated {
                SignInView(authViewModel: authVM)
            } else if let authVM = authViewModel,
                      let commitVM = commitmentVM,
                      let sessVM = sessionVM {
                mainTabView(authVM: authVM, commitVM: commitVM, sessVM: sessVM)
            }
        }
        .task {
            await initialize()
        }
        .onChange(of: authViewModel?.isAuthenticated) { _, newValue in
            if newValue == true {
                Task { await loadUserData() }
            }
        }
    }

    // MARK: - Splash

    private var splashView: some View {
        VStack(spacing: 16) {
            Image(systemName: "lock.fill")
                .font(.system(size: 48))
                .foregroundStyle(AppColors.primary)

            Text("Lock In")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.background)
    }

    // MARK: - Main Tab View

    private func mainTabView(
        authVM: AuthViewModel,
        commitVM: CommitmentViewModel,
        sessVM: SessionViewModel
    ) -> some View {
        TabView {
            HomeView(
                commitmentVM: commitVM,
                sessionVM: sessVM,
                userName: userName
            )
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }

            CreateCommitmentView(commitmentVM: commitVM)
                .tabItem {
                    Label("Lock In", systemImage: "plus.circle.fill")
                }

            ProfileView(
                authViewModel: authVM,
                commitmentVM: commitVM,
                notificationService: notificationService,
                userName: userName,
                userEmail: userEmail
            )
            .tabItem {
                Label("Profile", systemImage: "person.fill")
            }
        }
        .tint(AppColors.primary)
        .task {
            await commitVM.fetchActiveCommitment()
            await notificationService.requestPermission()
        }
    }

    // MARK: - Initialization

    private func initialize() async {
        let authVM = AuthViewModel(authService: authService)
        self.authViewModel = authVM

        await authVM.checkSession()

        let apiService = APIService(authService: authService)
        let paymentService = PaymentService()
        let locationService = LocationService()
        let motionService = MotionService()

        commitmentVM = CommitmentViewModel(apiService: apiService, paymentService: paymentService)
        sessionVM = SessionViewModel(locationService: locationService, motionService: motionService)

        if authVM.isAuthenticated {
            await loadUserData()
        }

        isReady = true
    }

    private func loadUserData() async {
        guard let commitVM = commitmentVM else { return }
        // Fetch user profile
        let apiService = APIService(authService: authService)
        do {
            let user = try await apiService.getCurrentUser()
            userName = user.displayName
            userEmail = user.email
        } catch {
            // Use fallback name
        }
        await commitVM.fetchActiveCommitment()
    }
}
