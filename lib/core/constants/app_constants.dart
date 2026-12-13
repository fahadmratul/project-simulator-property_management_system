class AppConstants {
  static const String appName = 'Property Management System';
  static const String appTagline = 'Trusted Platform for Buying & Selling Flats & Land';
  static const String appVersion = '1.1.0';

  // Supported Property Types
  static const String typeFlat = 'Flat';
  static const String typeLand = 'Land';

  // Listing Status Strings
  static const String statusDraft = 'Draft';
  static const String statusPending = 'Pending';
  static const String statusApproved = 'Approved';
  static const String statusAvailable = 'Available';
  static const String statusReserved = 'Reserved';
  static const String statusSold = 'Sold';
  static const String statusRejected = 'Rejected';

  // User Roles (Regular roles vs Admin)
  static const String roleCustomer = 'Customer';
  static const String roleBuyer = 'Buyer';
  static const String roleSeller = 'Seller';
  static const String roleAgent = 'Agent';
  static const String roleAdmin = 'Admin';

  static const List<String> regularRoles = [
    roleCustomer,
    roleBuyer,
    roleSeller,
    roleAgent,
  ];

  // Verification Statuses
  static const String verificationNotVerified = 'Not Verified';
  static const String verificationPending = 'Pending';
  static const String verificationVerified = 'Verified';
  static const String verificationRejected = 'Rejected';

  // Property Report Statuses
  static const String reportPending = 'Pending';
  static const String reportUnderReview = 'Under Review';
  static const String reportFixed = 'Fixed';
  static const String reportRejected = 'Rejected';

  static const List<String> reportStatuses = [
    reportPending,
    reportUnderReview,
    reportFixed,
    reportRejected,
  ];

  static const List<String> reportReasons = [
    'Misleading Information / Fake Listing',
    'Incorrect Price or Property Size',
    'Ownership or Title Dispute',
    'Duplicate or Spam Listing',
    'Inappropriate Photos or Content',
    'Already Sold / Unavailable',
    'Other Issue',
  ];

  // User Identity Verification Document Types
  static const List<String> verificationDocumentTypes = [
    'National ID Card (NID)',
    'Passport',
    'Driving License',
    'Trade / Brokerage License (RAJUK/REHAB)',
    'TIN Certificate',
  ];

  // Divisions & Districts (Bangladesh focus as per PMS specs)
  static const List<String> divisions = [
    'Dhaka',
    'Chattogram',
    'Rajshahi',
    'Khulna',
    'Sylhet',
    'Barishal',
    'Rangpur',
    'Mymensingh',
  ];

  static const Map<String, List<String>> districtsByDivision = {
    'Dhaka': ['Dhaka', 'Gazipur', 'Narayanganj', 'Tangail', 'Narsingdi', 'Faridpur'],
    'Chattogram': ['Chattogram', 'Cox\'s Bazar', 'Cumilla', 'Feni', 'Noakhali'],
    'Rajshahi': ['Rajshahi', 'Bogura', 'Pabna', 'Sirajganj', 'Naogaon'],
    'Khulna': ['Khulna', 'Jashore', 'Kushtia', 'Satkhira'],
    'Sylhet': ['Sylhet', 'Moulvibazar', 'Habiganj', 'Sunamganj'],
    'Barishal': ['Barishal', 'Patuakhali', 'Bhola', 'Jhalokathi'],
    'Rangpur': ['Rangpur', 'Dinajpur', 'Kurigram'],
    'Mymensingh': ['Mymensingh', 'Jamalpur', 'Netrokona'],
  };

  static const List<String> popularAreasDhaka = [
    'Gulshan 1',
    'Gulshan 2',
    'Banani',
    'Dhanmondi',
    'Uttara Sector 3',
    'Uttara Sector 11',
    'Bashundhara R/A',
    'Mirpur DOHS',
    'Baridhara DOHS',
    'Mohakhali DOHS',
    'Purbachal New Town',
    'Banasree',
    'Lalmatia',
    'Mohammadpur',
  ];

  // Property Document Types
  static const List<String> documentTypes = [
    'Title Deed (Kabala)',
    'Mutation Certificate (Namjari)',
    'CS/SA/RS/BS Khatian',
    'Building Approval Plan (RAJUK/CDA)',
    'Up-to-Date Land Tax Receipt (Dakhila)',
    'No Objection Certificate (NOC)',
    'Layout & Survey Map',
  ];
}
