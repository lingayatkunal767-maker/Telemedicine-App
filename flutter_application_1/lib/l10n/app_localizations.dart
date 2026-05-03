// ─── AppLocalizations ──────────────────────────────────────────────────────────
// Lightweight, zero-dependency i18n for English, Hindi and Marathi.
// Usage:  AppLocalizations.t.welcomeBack
// Language is driven by the global [appLang] ValueNotifier in main.dart.

// ignore_for_file: non_constant_identifier_names, library_private_types_in_public_api

/// Supported languages
enum AppLanguage { english, hindi, marathi }

class _Strings {
  const _Strings({
    required this.appName,
    required this.tagline,
    // ── Language selection ──────────────────────────────────────
    required this.chooseLanguage,
    required this.chooseLanguageSub,
    required this.continueBtn,
    // ── Onboarding ──────────────────────────────────────────────
    required this.skip,
    required this.getStarted,
    required this.slide1Title,
    required this.slide1Desc,
    required this.slide2Title,
    required this.slide2Desc,
    required this.slide3Title,
    required this.slide3Desc,
    // ── Auth ────────────────────────────────────────────────────
    required this.welcomeBack,
    required this.enterCredentials,
    required this.emailAddress,
    required this.password,
    required this.forgotPassword,
    required this.login,
    required this.orContinueWith,
    required this.signInGoogle,
    required this.noAccount,
    required this.signUp,
    required this.createAccount,
    required this.alreadyHaveAccount,
    required this.loginNow,
    required this.firstName,
    required this.lastName,
    required this.mobile,
    required this.dateOfBirth,
    required this.register,
    required this.selectRole,
    // ── Patient Home ─────────────────────────────────────────────
    required this.goodMorning,
    required this.welcomeHome,
    required this.searchHint,
    required this.ourServices,
    required this.seeAll,
    required this.seeLess,
    required this.upcomingAppointments,
    required this.viewAll,
    required this.yourHealthSummary,
    required this.lookingGood,
    required this.quickActions,
    required this.aiSymptomChecker,
    required this.orderMedicines,
    required this.emergencyCallAmbulance, // ── Services ─────────────────────────────────────────────────
    required this.appointments,
    required this.medicines,
    required this.callService,
    required this.aiChecker,
    required this.healthRecords,
    required this.videoConsult,
    required this.aiAssistance,
    // ── Bottom nav ───────────────────────────────────────────────
    required this.navHome,
    required this.navAppointments,
    required this.navRecords,
    required this.navMedicines,
    required this.navProfile,
    // ── Misc ─────────────────────────────────────────────────────
    required this.confirmLabel,
    required this.pendingLabel,
    required this.notificationsLabel,
    required this.searchBtn,
    required this.comingSoon,
    required this.selectLanguage,
    required this.enterEmail,
    required this.invalidEmail,
    required this.enterPassword,
    required this.enterName,
    required this.enterMobile,
    required this.selectDob,
    required this.verifyOtp,
    required this.resendOtp,
    required this.otpSentTo,
    required this.incorrectOtp,
    required this.enterCompleteOtp,
    required this.today,
    required this.online,
    required this.inClinic,
    // ── Doctor/Pharma Home ────────────────────────────────────
    required this.drWelcome,
    required this.quickServices,
    required this.topDoctors,
    required this.navMessages,
    required this.bookBtn,
    required this.consultService,
    required this.pharmacyService,
    required this.labTestService,
    required this.ambulanceService,
    required this.loggedInAs,
    // ── Patient Profile ────────────────────────────────────────
    required this.patientProfile,
    required this.nameLabel,
    required this.ageLabel,
    required this.genderLabel,
    required this.addressLabel,
    required this.allergiesLabel,
    required this.chronicConditions,
    required this.appSettings,
    required this.languageLabel,
    required this.saveProfile,
    required this.navAiCheck,
    required this.navMore,
    required this.enterAddress,
    // ── Doctor/Pharmacist Signup ───────────────────────────────
    required this.doctorRegistration,
    required this.pharmacistRegistration,
    required this.fillAllSections,
    required this.personalInfo,
    required this.contactAccount,
    required this.submitForReview,
    required this.applicationSubmitted,
    required this.goToLogin,
  });

  final String appName;
  final String tagline;
  final String chooseLanguage;
  final String chooseLanguageSub;
  final String continueBtn;
  final String skip;
  final String getStarted;
  final String slide1Title;
  final String slide1Desc;
  final String slide2Title;
  final String slide2Desc;
  final String slide3Title;
  final String slide3Desc;
  final String welcomeBack;
  final String enterCredentials;
  final String emailAddress;
  final String password;
  final String forgotPassword;
  final String login;
  final String orContinueWith;
  final String signInGoogle;
  final String noAccount;
  final String signUp;
  final String createAccount;
  final String alreadyHaveAccount;
  final String loginNow;
  final String firstName;
  final String lastName;
  final String mobile;
  final String dateOfBirth;
  final String register;
  final String selectRole;
  final String goodMorning;
  final String welcomeHome;
  final String searchHint;
  final String ourServices;
  final String seeAll;
  final String seeLess;
  final String upcomingAppointments;
  final String viewAll;
  final String yourHealthSummary;
  final String lookingGood;
  final String quickActions;
  final String aiSymptomChecker;
  final String orderMedicines;
  final String emergencyCallAmbulance;
  final String appointments;
  final String medicines;
  final String callService;
  final String aiChecker;
  final String healthRecords;
  final String videoConsult;
  final String aiAssistance;
  final String navHome;
  final String navAppointments;
  final String navRecords;
  final String navMedicines;
  final String navProfile;
  final String confirmLabel;
  final String pendingLabel;
  final String notificationsLabel;
  final String searchBtn;
  final String comingSoon;
  final String selectLanguage;
  final String enterEmail;
  final String invalidEmail;
  final String enterPassword;
  final String enterName;
  final String enterMobile;
  final String selectDob;
  final String verifyOtp;
  final String resendOtp;
  final String otpSentTo;
  final String incorrectOtp;
  final String enterCompleteOtp;
  final String today;
  final String online;
  final String inClinic;
  final String drWelcome;
  final String quickServices;
  final String topDoctors;
  final String navMessages;
  final String bookBtn;
  final String consultService;
  final String pharmacyService;
  final String labTestService;
  final String ambulanceService;
  final String loggedInAs;
  final String patientProfile;
  final String nameLabel;
  final String ageLabel;
  final String genderLabel;
  final String addressLabel;
  final String allergiesLabel;
  final String chronicConditions;
  final String appSettings;
  final String languageLabel;
  final String saveProfile;
  final String navAiCheck;
  final String navMore;
  final String enterAddress;
  final String doctorRegistration;
  final String pharmacistRegistration;
  final String fillAllSections;
  final String personalInfo;
  final String contactAccount;
  final String submitForReview;
  final String applicationSubmitted;
  final String goToLogin;
}

// ─── English ──────────────────────────────────────────────────────────────────
const _en = _Strings(
  appName: 'Upchar Sathi',
  tagline: 'Your health, our priority',
  chooseLanguage: 'Choose Your Language',
  chooseLanguageSub: 'Select your preferred language\nto continue',
  continueBtn: 'Continue',
  skip: 'Skip',
  getStarted: 'Get Started',
  slide1Title: 'Your Best\nMedical Assistant',
  slide1Desc: 'Get specialized medical services\nanytime, anywhere — 24/7.',
  slide2Title: 'Consult Doctors\nInstantly Online',
  slide2Desc:
      'Video & chat with top specialists\nfrom the comfort of your home.',
  slide3Title: 'Your Health,\nOur Priority',
  slide3Desc: 'Track health, order medicines\nand get lab tests at your door.',
  welcomeBack: 'Welcome Back',
  enterCredentials: 'Enter your credentials to continue',
  emailAddress: 'Email Address',
  password: 'Password',
  forgotPassword: 'Forgot Password?',
  login: 'Login',
  orContinueWith: 'Or continue with',
  signInGoogle: 'Sign in with Google',
  noAccount: "Don't have an account?",
  signUp: 'Sign Up',
  createAccount: 'Create an account to continue!',
  alreadyHaveAccount: 'Already have an account?',
  loginNow: 'Login',
  firstName: 'First Name',
  lastName: 'Last Name',
  mobile: 'Mobile Number',
  dateOfBirth: 'Date of Birth',
  register: 'Register',
  selectRole: 'Select your role',
  goodMorning: 'Good Morning! 👋',
  welcomeHome: 'Welcome Back',
  searchHint: 'Search doctors, medicines...',
  ourServices: 'Our Services',
  seeAll: 'See All',
  seeLess: 'See Less',
  upcomingAppointments: 'Upcoming Appointments',
  viewAll: 'View All',
  yourHealthSummary: 'Your Health Summary',
  lookingGood: 'Looking Good! 🎉',
  quickActions: 'Quick Actions',
  aiSymptomChecker: 'AI Symptom\nChecker',
  orderMedicines: 'Order\nMedicines',
  emergencyCallAmbulance: 'Emergency  •  Call Ambulance',
  appointments: 'Appointments',
  medicines: 'Medicines',
  callService: 'Call Service',
  aiChecker: 'AI Checker',
  healthRecords: 'Health Records',
  videoConsult: 'Video Consult',
  aiAssistance: 'AI Assistance',
  navHome: 'Home',
  navAppointments: 'Visits',
  navRecords: 'Records',
  navMedicines: 'Medicines',
  navProfile: 'Profile',
  confirmLabel: 'Confirmed',
  pendingLabel: 'Pending',
  notificationsLabel: 'Notifications',
  searchBtn: 'Search',
  comingSoon: 'Coming soon',
  selectLanguage: 'Select Language',
  enterEmail: 'Enter your email',
  invalidEmail: 'Invalid email',
  enterPassword: 'Enter your password',
  enterName: 'Enter your name',
  enterMobile: 'Enter mobile number',
  selectDob: 'Please select your date of birth',
  verifyOtp: 'Verify OTP',
  resendOtp: 'Resend OTP',
  otpSentTo: 'OTP sent to',
  incorrectOtp: 'Incorrect OTP. Please try again.',
  enterCompleteOtp: 'Please enter the complete 6-digit OTP',
  today: 'Today',
  online: 'Online Video',
  inClinic: 'In-Clinic',
  drWelcome: 'Dr. Welcome',
  quickServices: 'Quick Services',
  topDoctors: 'Top Doctors',
  navMessages: 'Messages',
  bookBtn: 'Book',
  consultService: 'Consult',
  pharmacyService: 'Pharmacy',
  labTestService: 'Lab Test',
  ambulanceService: 'Ambulance',
  loggedInAs: 'Logged in as:',
  patientProfile: 'Patient Profile',
  nameLabel: 'Name',
  ageLabel: 'Age',
  genderLabel: 'Gender',
  addressLabel: 'Address',
  allergiesLabel: 'Allergies',
  chronicConditions: 'Chronic Conditions',
  appSettings: 'App Settings',
  languageLabel: 'Language',
  saveProfile: 'Save Profile',
  navAiCheck: 'AI Check',
  navMore: 'More',
  enterAddress: 'Enter your address',
  doctorRegistration: 'Doctor Registration',
  pharmacistRegistration: 'Pharmacist Registration',
  fillAllSections: 'Fill all sections to register',
  personalInfo: 'Personal Information',
  contactAccount: 'Contact & Account',
  submitForReview: 'Submit for Review',
  applicationSubmitted: 'Application Submitted!',
  goToLogin: 'Go to Login',
);

// ─── Hindi ────────────────────────────────────────────────────────────────────
const _hi = _Strings(
  appName: 'उपचार साथी',
  tagline: 'आपका स्वास्थ्य, हमारी ज़िम्मेदारी',
  chooseLanguage: 'अपनी भाषा चुनें',
  chooseLanguageSub: 'जारी रखने के लिए अपनी\nपसंदीदा भाषा चुनें',
  continueBtn: 'जारी रखें',
  skip: 'छोड़ें',
  getStarted: 'शुरू करें',
  slide1Title: 'आपका सबसे अच्छा\nस्वास्थ्य सहायक',
  slide1Desc: 'किसी भी समय, कहीं से भी विशेषज्ञ\nचिकित्सा सेवाएं पाएं — 24/7.',
  slide2Title: 'ऑनलाइन डॉक्टरों से\nतुरंत परामर्श करें',
  slide2Desc: 'घर की सुविधा से वीडियो और चैट से\nशीर्ष विशेषज्ञों से बात करें।',
  slide3Title: 'आपका स्वास्थ्य,\nहमारी प्राथमिकता',
  slide3Desc: 'स्वास्थ्य ट्रैक करें, दवाएं मंगाएं\nऔर लैब जांच घर पर पाएं।',
  welcomeBack: 'वापस आपका स्वागत है',
  enterCredentials: 'जारी रखने के लिए अपनी जानकारी दर्ज करें',
  emailAddress: 'ईमेल पता',
  password: 'पासवर्ड',
  forgotPassword: 'पासवर्ड भूल गए?',
  login: 'लॉग इन',
  orContinueWith: 'या जारी रखें',
  signInGoogle: 'Google से साइन इन करें',
  noAccount: 'खाता नहीं है?',
  signUp: 'साइन अप करें',
  createAccount: 'जारी रखने के लिए खाता बनाएं!',
  alreadyHaveAccount: 'पहले से खाता है?',
  loginNow: 'लॉग इन करें',
  firstName: 'पहला नाम',
  lastName: 'उपनाम',
  mobile: 'मोबाइल नंबर',
  dateOfBirth: 'जन्म तिथि',
  register: 'रजिस्टर करें',
  selectRole: 'अपनी भूमिका चुनें',
  goodMorning: 'शुभ प्रभात! 👋',
  welcomeHome: 'आपका स्वागत है',
  searchHint: 'डॉक्टर, दवाएं खोजें...',
  ourServices: 'हमारी सेवाएं',
  seeAll: 'सभी देखें',
  seeLess: 'कम देखें',
  upcomingAppointments: 'आगामी अपॉइंटमेंट',
  viewAll: 'सभी देखें',
  yourHealthSummary: 'आपका स्वास्थ्य सारांश',
  lookingGood: 'बहुत अच्छा! 🎉',
  quickActions: 'त्वरित क्रियाएं',
  aiSymptomChecker: 'AI लक्षण\nजांचकर्ता',
  orderMedicines: 'दवाईं\nमंगाएं',
  emergencyCallAmbulance: 'आपातकाल  •  एम्बुलेंस बुलाएं',
  appointments: 'अपॉइंटमेंट',
  medicines: 'दवाएं',
  callService: 'कॉल सेवा',
  aiChecker: 'AI जांचकर्ता',
  healthRecords: 'स्वास्थ्य रिकॉर्ड',
  videoConsult: 'वीडियो परामर्श',
  aiAssistance: 'AI सहायता',
  navHome: 'होम',
  navAppointments: 'अपॉइंटमेंट',
  navRecords: 'रिकॉर्ड',
  navMedicines: 'दवाएं',
  navProfile: 'प्रोफ़ाइल',
  confirmLabel: 'पुष्टि हुई',
  pendingLabel: 'प्रतीक्षारत',
  notificationsLabel: 'सूचनाएं',
  searchBtn: 'खोजें',
  comingSoon: 'जल्द आ रहा है',
  selectLanguage: 'भाषा चुनें',
  enterEmail: 'अपना ईमेल दर्ज करें',
  invalidEmail: 'अमान्य ईमेल',
  enterPassword: 'अपना पासवर्ड दर्ज करें',
  enterName: 'अपना नाम दर्ज करें',
  enterMobile: 'मोबाइल नंबर दर्ज करें',
  selectDob: 'कृपया जन्म तिथि चुनें',
  verifyOtp: 'OTP सत्यापित करें',
  resendOtp: 'OTP फिर भेजें',
  otpSentTo: 'OTP भेजा गया',
  incorrectOtp: 'गलत OTP। कृपया पुनः प्रयास करें।',
  enterCompleteOtp: 'कृपया पूरा 6-अंकीय OTP दर्ज करें',
  today: 'आज',
  online: 'ऑनलाइन वीडियो',
  inClinic: 'क्लिनिक में',
  drWelcome: 'डॉ. आपका स्वागत है',
  quickServices: 'त्वरित सेवाएं',
  topDoctors: 'शीर्ष डॉक्टर',
  navMessages: 'संदेश',
  bookBtn: 'बुक करें',
  consultService: 'परामर्श',
  pharmacyService: 'फार्मेसी',
  labTestService: 'लैब टेस्ट',
  ambulanceService: 'एम्बुलेंस',
  loggedInAs: 'लॉग इन:',
  patientProfile: 'रोगी प्रोफ़ाइल',
  nameLabel: 'नाम',
  ageLabel: 'आयु',
  genderLabel: 'लिंग',
  addressLabel: 'पता',
  allergiesLabel: 'एलर्जी',
  chronicConditions: 'पुरानी बीमारियां',
  appSettings: 'ऐप सेटिंग्स',
  languageLabel: 'भाषा',
  saveProfile: 'प्रोफ़ाइल सहेजें',
  navAiCheck: 'AI जांच',
  navMore: 'अधिक',
  enterAddress: 'अपना पता दर्ज करें',
  doctorRegistration: 'डॉक्टर पंजीकरण',
  pharmacistRegistration: 'फार्मासिस्ट पंजीकरण',
  fillAllSections: 'पंजीकरण के लिए सभी अनुभाग भरें',
  personalInfo: 'व्यक्तिगत जानकारी',
  contactAccount: 'संपर्क और खाता',
  submitForReview: 'समीक्षा हेतु जमा करें',
  applicationSubmitted: 'आवेदन जमा हो गया!',
  goToLogin: 'लॉगिन पर जाएं',
);

// ─── Marathi ──────────────────────────────────────────────────────────────────
const _mr = _Strings(
  appName: 'उपचार साथी',
  tagline: 'तुमचे आरोग्य, आमची जबाबदारी',
  chooseLanguage: 'तुमची भाषा निवडा',
  chooseLanguageSub: 'सुरू ठेवण्यासाठी तुमची\nपसंतीची भाषा निवडा',
  continueBtn: 'पुढे जा',
  skip: 'वगळा',
  getStarted: 'सुरू करा',
  slide1Title: 'तुमचा सर्वोत्तम\nआरोग्य सहाय्यक',
  slide1Desc: 'कधीही, कुठूनही तज्ज्ञ वैद्यकीय\nसेवा मिळवा — 24/7.',
  slide2Title: 'ऑनलाइन डॉक्टरांशी\nत्वरित सल्ला घ्या',
  slide2Desc: 'घरच्या सोयीतून व्हिडिओ व चॅटद्वारे\nतज्ज्ञ डॉक्टरांशी बोला.',
  slide3Title: 'तुमचे आरोग्य,\nआमची प्राथमिकता',
  slide3Desc: 'आरोग्य ट्रॅक करा, औषधे मागवा\nआणि लॅब तपासणी घरी मिळवा.',
  welcomeBack: 'परत स्वागत आहे',
  enterCredentials: 'सुरू ठेवण्यासाठी आपली माहिती प्रविष्ट करा',
  emailAddress: 'ईमेल पत्ता',
  password: 'पासवर्ड',
  forgotPassword: 'पासवर्ड विसरलात?',
  login: 'लॉगिन',
  orContinueWith: 'किंवा सुरू ठेवा',
  signInGoogle: 'Google ने साइन इन करा',
  noAccount: 'खाते नाही?',
  signUp: 'साइन अप करा',
  createAccount: 'सुरू ठेवण्यासाठी खाते तयार करा!',
  alreadyHaveAccount: 'आधीच खाते आहे?',
  loginNow: 'लॉगिन करा',
  firstName: 'पहिले नाव',
  lastName: 'आडनाव',
  mobile: 'मोबाइल नंबर',
  dateOfBirth: 'जन्म तारीख',
  register: 'नोंदणी करा',
  selectRole: 'तुमची भूमिका निवडा',
  goodMorning: 'शुभ सकाळ! 👋',
  welcomeHome: 'आपले स्वागत आहे',
  searchHint: 'डॉक्टर, औषधे शोधा...',
  ourServices: 'आमच्या सेवा',
  seeAll: 'सर्व पहा',
  seeLess: 'कमी पहा',
  upcomingAppointments: 'आगामी भेटी',
  viewAll: 'सर्व पहा',
  yourHealthSummary: 'तुमचा आरोग्य सारांश',
  lookingGood: 'खूप छान! 🎉',
  quickActions: 'जलद क्रिया',
  aiSymptomChecker: 'AI लक्षण\nतपासक',
  orderMedicines: 'औषधे\nमागवा',
  emergencyCallAmbulance: 'आणीबाणी  •  रुग्णवाहिका बोलवा',
  appointments: 'भेटी',
  medicines: 'औषधे',
  callService: 'कॉल सेवा',
  aiChecker: 'AI तपासक',
  healthRecords: 'आरोग्य नोंदी',
  videoConsult: 'व्हिडिओ सल्ला',
  aiAssistance: 'AI सहाय्यता',
  navHome: 'होम',
  navAppointments: 'भेटी',
  navRecords: 'नोंदी',
  navMedicines: 'औषधे',
  navProfile: 'प्रोफाइल',
  confirmLabel: 'पुष्टी झाली',
  pendingLabel: 'प्रलंबित',
  notificationsLabel: 'सूचना',
  searchBtn: 'शोधा',
  comingSoon: 'लवकरच येत आहे',
  selectLanguage: 'भाषा निवडा',
  enterEmail: 'तुमचा ईमेल प्रविष्ट करा',
  invalidEmail: 'अवैध ईमेल',
  enterPassword: 'तुमचा पासवर्ड प्रविष्ट करा',
  enterName: 'तुमचे नाव प्रविष्ट करा',
  enterMobile: 'मोबाइल नंबर प्रविष्ट करा',
  selectDob: 'कृपया जन्म तारीख निवडा',
  verifyOtp: 'OTP सत्यापित करा',
  resendOtp: 'OTP पुन्हा पाठवा',
  otpSentTo: 'OTP पाठवला',
  incorrectOtp: 'चुकीचा OTP. कृपया पुन्हा प्रयत्न करा.',
  enterCompleteOtp: 'कृपया पूर्ण 6-अंकी OTP प्रविष्ट करा',
  today: 'आज',
  online: 'ऑनलाइन व्हिडिओ',
  inClinic: 'क्लिनिकमध्ये',
  drWelcome: 'डॉ. आपले स्वागत आहे',
  quickServices: 'जलद सेवा',
  topDoctors: 'शीर्ष डॉक्टर',
  navMessages: 'संदेश',
  bookBtn: 'बुक करा',
  consultService: 'सल्ला',
  pharmacyService: 'फार्मसी',
  labTestService: 'लॅब चाचणी',
  ambulanceService: 'रुग्णवाहिका',
  loggedInAs: 'लॉगिन:',
  patientProfile: 'रुग्ण प्रोफाइल',
  nameLabel: 'नाव',
  ageLabel: 'वय',
  genderLabel: 'लिंग',
  addressLabel: 'पत्ता',
  allergiesLabel: 'अॅलर्जी',
  chronicConditions: 'जुनाट आजार',
  appSettings: 'अँप सेटिंग्ज',
  languageLabel: 'भाषा',
  saveProfile: 'प्रोफाइल जतन करा',
  navAiCheck: 'AI तपास',
  navMore: 'अधिक',
  enterAddress: 'तुमचा पत्ता प्रविष्ट करा',
  doctorRegistration: 'डॉक्टर नोंदणी',
  pharmacistRegistration: 'फार्मासिस्ट नोंदणी',
  fillAllSections: 'नोंदणीसाठी सर्व विभाग भरा',
  personalInfo: 'वैयक्तिक माहिती',
  contactAccount: 'संपर्क आणि खाते',
  submitForReview: 'पुनरावलोकनासाठी सबमिट करा',
  applicationSubmitted: 'अर्ज सबमिट झाला!',
  goToLogin: 'लॉगिनवर जा',
);

// ─── Public accessor ──────────────────────────────────────────────────────────
/// Returns translated strings for the given [languageCode].
/// [languageCode] values: 'English', 'Hindi', 'Marathi'
_Strings tr(String languageCode) {
  switch (languageCode) {
    case 'Hindi':
      return _hi;
    case 'Marathi':
      return _mr;
    default:
      return _en;
  }
}

/// Convenience alias – call with the current language from [appLang].
/// Example:  L.welcomeBack   (where L = AppLocalizations.of(appLang.value))
typedef AppStrings = _Strings;
