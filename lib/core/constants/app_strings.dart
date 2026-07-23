/// App String Constants
/// All user-facing strings centralized for easy localization in future phases.
library;

class AppStrings {
  AppStrings._();

  // ─── App Info ─────────────────────────────────────────────────────────────
  static const String appName = 'MediCare Pro';
  static const String appTagline = 'Your Health, Our Priority';
  static const String appVersion = 'Version 1.0.0';
  static const String hospitalName = 'MediCare General Hospital';
  static const String hospitalAddress =
      '123 Healthcare Avenue, Medical District, Karachi, Pakistan';
  static const String hospitalPhone = '+92-21-35678900';
  static const String hospitalEmail = 'info@medicarepro.com';
  static const String hospitalWebsite = 'www.medicarepro.com';

  // ─── Splash ───────────────────────────────────────────────────────────────
  static const String loadingText = 'Preparing your health dashboard...';

  // ─── Welcome ──────────────────────────────────────────────────────────────
  static const String welcomeTitle = 'Welcome to MediCare Pro';
  static const String welcomeSubtitle =
      'Your all-in-one smart hospital management solution. Book appointments, track health records, and connect with top doctors.';
  static const String getStarted = 'Get Started';
  static const String alreadyHaveAccount = 'Already have an account? ';
  static const String signIn = 'Sign In';

  // ─── Auth — Login ─────────────────────────────────────────────────────────
  static const String login = 'Login';
  static const String loginTitle = 'Welcome Back';
  static const String loginSubtitle = 'Sign in to your account';
  static const String emailLabel = 'Email Address';
  static const String emailHint = 'Enter your email';
  static const String passwordLabel = 'Password';
  static const String passwordHint = 'Enter your password';
  static const String rememberMe = 'Remember Me';
  static const String forgotPassword = 'Forgot Password?';
  static const String dontHaveAccount = "Don't have an account? ";
  static const String register = 'Register';
  static const String orContinueWith = 'Or continue with';
  static const String continueWithGoogle = 'Continue with Google';
  static const String continueWithFacebook = 'Continue with Facebook';

  // ─── Auth — Register ──────────────────────────────────────────────────────
  static const String registerTitle = 'Create Account';
  static const String registerSubtitle = 'Join MediCare Pro today';
  static const String fullNameLabel = 'Full Name';
  static const String fullNameHint = 'Enter your full name';
  static const String phoneLabel = 'Phone Number';
  static const String phoneHint = 'Enter your phone number';
  static const String confirmPasswordLabel = 'Confirm Password';
  static const String confirmPasswordHint = 'Re-enter your password';
  static const String genderLabel = 'Gender';
  static const String male = 'Male';
  static const String female = 'Female';
  static const String other = 'Other';
  static const String bloodGroupLabel = 'Blood Group';
  static const String dateOfBirthLabel = 'Date of Birth';
  static const String selectDate = 'Select Date';
  static const String agreeToTerms = 'I agree to the Terms & Conditions and Privacy Policy';
  static const String createAccount = 'Create Account';

  // ─── Auth — Forgot Password ───────────────────────────────────────────────
  static const String forgotPasswordTitle = 'Forgot Password?';
  static const String forgotPasswordSubtitle =
      "Enter your registered email and we'll send you a password reset link.";
  static const String sendResetLink = 'Send Reset Link';
  static const String resetEmailSent = 'Reset Email Sent!';
  static const String resetEmailSentMessage =
      'A password reset link has been sent to your email address. Please check your inbox.';

  // ─── Dashboard ────────────────────────────────────────────────────────────
  static const String dashboard = 'Dashboard';
  static const String goodMorning = 'Good Morning,';
  static const String goodAfternoon = 'Good Afternoon,';
  static const String goodEvening = 'Good Evening,';
  static const String searchHint = 'Search doctors, departments...';
  static const String upcomingAppointment = 'Upcoming Appointment';
  static const String departments = 'Departments';
  static const String quickActions = 'Quick Actions';
  static const String todaysDoctors = "Today's Available Doctors";
  static const String recentNotifications = 'Recent Notifications';
  static const String viewAll = 'View All';
  static const String hospitalStats = 'Hospital Statistics';
  static const String bookAppointment = 'Book Appointment';
  static const String newAppointment = 'New Appointment';

  // ─── Doctors ──────────────────────────────────────────────────────────────
  static const String doctors = 'Doctors';
  static const String doctorList = 'Our Doctors';
  static const String doctorDetails = 'Doctor Details';
  static const String searchDoctors = 'Search doctors...';
  static const String filterBySpecialty = 'Filter by Specialty';
  static const String allSpecialties = 'All Specialties';
  static const String experience = 'Experience';
  static const String rating = 'Rating';
  static const String availability = 'Availability';
  static const String available = 'Available';
  static const String unavailable = 'Unavailable';
  static const String yearsExperience = 'yrs exp.';
  static const String biography = 'Biography';
  static const String qualifications = 'Qualifications';
  static const String specialization = 'Specialization';
  static const String workingHospital = 'Hospital';
  static const String availableDays = 'Available Days';
  static const String consultationFee = 'Consultation Fee';
  static const String patientReviews = 'Patient Reviews';
  static const String bookNow = 'Book Appointment';
  static const String noDoctorsFound = 'No doctors found';
  static const String noDoctorsFoundMessage =
      'Try adjusting your search or filter criteria.';

  // ─── Patients ─────────────────────────────────────────────────────────────
  static const String patients = 'Patients';
  static const String patientManagement = 'Patient Management';
  static const String searchPatients = 'Search patients...';
  static const String medicalHistory = 'Medical History';
  static const String addPatient = 'Add Patient';
  static const String age = 'Age';
  static const String bloodGroup = 'Blood Group';
  static const String noPatientFound = 'No patients found';

  // ─── Appointments ─────────────────────────────────────────────────────────
  static const String appointments = 'Appointments';
  static const String appointmentBooking = 'Book Appointment';
  static const String appointmentHistory = 'Appointment History';
  static const String selectDoctor = 'Select Doctor';
  static const String selectPatient = 'Select Patient';
  static const String selectDate2 = 'Select Date';
  static const String selectTime = 'Select Time';
  static const String reasonForVisit = 'Reason for Visit';
  static const String reasonHint = 'Describe your symptoms or reason...';
  static const String priority = 'Priority';
  static const String normal = 'Normal';
  static const String urgent = 'Urgent';
  static const String emergency = 'Emergency';
  static const String setReminder = 'Set Reminder';
  static const String bookAppointmentButton = 'Book Appointment';
  static const String appointmentBooked = 'Appointment Booked!';
  static const String appointmentBookedMessage =
      'Your appointment has been successfully booked. You will receive a confirmation shortly.';
  static const String upcoming = 'Upcoming';
  static const String completed = 'Completed';
  static const String cancelled = 'Cancelled';
  static const String noAppointments = 'No appointments found';

  // ─── Prescriptions ────────────────────────────────────────────────────────
  static const String prescriptions = 'Prescriptions';
  static const String medicines = 'Medicines';
  static const String instructions = 'Instructions';
  static const String prescribedBy = 'Prescribed By';
  static const String prescribedFor = 'Prescribed For';
  static const String downloadPrescription = 'Download PDF';
  static const String noPrescriptions = 'No prescriptions found';

  // ─── Medical Reports ──────────────────────────────────────────────────────
  static const String reports = 'Medical Reports';
  static const String uploadReport = 'Upload Report';
  static const String downloadReport = 'Download';
  static const String viewReport = 'View Report';
  static const String reportType = 'Report Type';
  static const String uploadDate = 'Upload Date';
  static const String noReports = 'No reports found';

  // ─── Notifications ────────────────────────────────────────────────────────
  static const String notifications = 'Notifications';
  static const String markAllRead = 'Mark All Read';
  static const String deleteNotification = 'Delete';
  static const String noNotifications = 'No notifications';
  static const String noNotificationsMessage =
      'You are all caught up! No new notifications.';

  // ─── Profile ──────────────────────────────────────────────────────────────
  static const String profile = 'Profile';
  static const String editProfile = 'Edit Profile';
  static const String personalInfo = 'Personal Information';
  static const String logout = 'Logout';
  static const String logoutConfirm = 'Are you sure you want to logout?';

  // ─── Settings ─────────────────────────────────────────────────────────────
  static const String settings = 'Settings';
  static const String darkMode = 'Dark Mode';
  static const String notificationSettings = 'Push Notifications';
  static const String language = 'Language';
  static const String privacyPolicy = 'Privacy Policy';
  static const String termsConditions = 'Terms & Conditions';
  static const String about = 'About';
  static const String fontSize = 'Font Size';

  // ─── About ────────────────────────────────────────────────────────────────
  static const String aboutTitle = 'About MediCare Pro';
  static const String missionTitle = 'Our Mission';
  static const String visionTitle = 'Our Vision';
  static const String missionText =
      'To provide accessible, affordable, and high-quality healthcare to every patient through innovation and compassion.';
  static const String visionText =
      'To be the leading smart hospital management platform that connects patients and doctors seamlessly.';
  static const String departmentsTitle = 'Our Departments';

  // ─── Contact ──────────────────────────────────────────────────────────────
  static const String contactUs = 'Contact Us';
  static const String yourName = 'Your Name';
  static const String yourEmail = 'Your Email';
  static const String subject = 'Subject';
  static const String message = 'Message';
  static const String sendMessage = 'Send Message';
  static const String getInTouch = 'Get in Touch';
  static const String findUs = 'Find Us';

  // ─── Validation ───────────────────────────────────────────────────────────
  static const String fieldRequired = 'This field is required';
  static const String invalidEmail = 'Please enter a valid email address';
  static const String passwordTooShort =
      'Password must be at least 8 characters';
  static const String passwordsDoNotMatch = 'Passwords do not match';
  static const String invalidPhone = 'Please enter a valid phone number';
  static const String selectDateRequired = 'Please select a date';
  static const String selectTimeRequired = 'Please select a time';
  static const String selectDoctorRequired = 'Please select a doctor';
  static const String acceptTerms = 'Please accept the Terms & Conditions';

  // ─── Common ───────────────────────────────────────────────────────────────
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String save = 'Save';
  static const String close = 'Close';
  static const String done = 'Done';
  static const String next = 'Next';
  static const String back = 'Back';
  static const String retry = 'Retry';
  static const String ok = 'OK';
  static const String yes = 'Yes';
  static const String no = 'No';
  static const String loading = 'Loading...';
  static const String noDataFound = 'No data found';
  static const String somethingWentWrong = 'Something went wrong';
  static const String tryAgain = 'Try Again';
  static const String seeAll = 'See All';
  static const String years = 'years';
  static const String pkr = 'PKR';

  // ─── 404 ──────────────────────────────────────────────────────────────────
  static const String pageNotFound = '404';
  static const String pageNotFoundTitle = 'Page Not Found';
  static const String pageNotFoundMessage =
      "Oops! The page you're looking for doesn't exist or has been moved.";
  static const String goHome = 'Go to Dashboard';

  // ─── Drawer ───────────────────────────────────────────────────────────────
  static const String home = 'Home';
  static const String myAppointments = 'My Appointments';
  static const String myPrescriptions = 'My Prescriptions';
  static const String myReports = 'Medical Reports';
  static const String helpSupport = 'Help & Support';
}
