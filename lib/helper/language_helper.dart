class LanguageHelper {
  static final Map<String, Map<String, String>> _translations = {
    'Welcome': {'English': 'Welcome!', 'தமிழ்': 'நல்வரவு!'},
    'Login': {'English': 'Login', 'தமிழ்': 'உள்நுழை'},
    'SignInPrompt': {
      'English': 'Hi, Enter your details to get sign in\nto your account',
      'தமிழ்': 'வணக்கம், உங்கள் கணக்கில் உள்நுழைய உங்கள் விவரங்களை உள்ளிடவும்',
    },
    'DepartmentName': {
      'English': 'Civil Supplies & Consumer Protection Department',
      'தமிழ்': 'உணவுப் பொருள் வழங்கல் மற்றும் நுகர்வோர் பாதுகாப்பு துறை',
    },
    'EnterEmail': {'English': 'Enter email', 'தமிழ்': 'மின்னஞ்சலை உள்ளிடவும்'},
    'EnterEmailOrMobile': {
      'English': 'Enter Email or Mobile number',
      'தமிழ்': 'மின்னஞ்சல் அல்லது மொபைல் எண்ணை உள்ளிடவும்',
    },
    'PleaseFillEmail': {
      'English': 'Please fill the email field',
      'தமிழ்': 'மின்னஞ்சல் புலத்தை நிரப்பவும்',
    },
    'EnterOTP': {'English': 'Enter your OTP', 'தமிழ்': 'OTP ஐ உள்ளிடவும்'},
    'SignUp': {'English': 'Sign Up', 'தமிழ்': 'பதிவுசெய்யவும்'},

    'NameLabel': {'English': 'Name', 'தமிழ்': 'பெயர்'},
    'NameHint': {'English': 'Your name', 'தமிழ்': 'உங்கள் பெயர்'},
    'EmailLabel': {'English': 'Email', 'தமிழ்': 'மின்னஞ்சல்'},
    'EmailHint': {'English': 'Your email', 'தமிழ்': 'உங்கள் மின்னஞ்சல்'},
    'PhoneLabel': {'English': 'Phone Number', 'தமிழ்': 'தொலைபேசி எண்'},
    'PhoneHint': {'English': 'Your number', 'தமிழ்': 'உங்கள் எண்'},
    'EmailVerify': {
      'English': 'Email Verify',
      'தமிழ்': 'மின்னஞ்சலை சரிபார்க்கவும்',
    },
    'Verify': {
      'English': 'Verify',
      'தமிழ்': 'சரிபார்க்கவும்',
    },
    'Register': {'English': 'Register', 'தமிழ்': 'பதிவுபெறவும்'},
    'OverView': {'English': 'OverView', 'தமிழ்': 'மேலோட்டம்'},
    'This Week Report': {
      'English': 'This Week Report',
      'தமிழ்': 'இந்த வார அறிக்கை',
    },
    'View more': {'English': 'View more', 'தமிழ்': 'மேலும் பார்க்க'},
    'Resend OTP': {'English': 'Resend OTP', 'தமிழ்': 'OTP மீண்டும் அனுப்பு'},
    'Edit Profile': {'English': 'Edit Profile', 'தமிழ்': 'சுயவிவரம் திருத்து'},
    'Your Tickets': {
      'English': 'Your Tickets',
      'தமிழ்': 'உங்கள் டிக்கெட்டுகள்',
    },
    'Support': {'English': 'Support', 'தமிழ்': 'ஆதரவு'},
    'Settings': {'English': 'Settings', 'தமிழ்': 'அமைப்புகள்'},
    'Login Out': {'English': 'Logout', 'தமிழ்': 'வெளியேறு'},
    'Personal Information': {
      'English': 'Personal Information',
      'தமிழ்': 'தனிப்பட்ட தகவல்',
    },
    'Personal Details': {
      'English': 'Personal Details',
      'தமிழ்': 'தனிப்பட்ட விவரங்கள்',
    },
    'Note - Please Fill the Details As Per The ID Proof': {
      'English': 'Note - Please fill the details as per the ID proof',
      'தமிழ்': 'குறிப்பு - அடையாள ஆவணத்தின் படி விவரங்களை நிரப்பவும்',
    },
    'First name': {'English': 'First name', 'தமிழ்': 'முதல் பெயர்'},
    'Last name': {'English': 'Last name', 'தமிழ்': 'கடைசி பெயர்'},
    'Gender': {'English': 'Gender', 'தமிழ்': 'பாலினம்'},
    'Select option': {
      'English': 'Select option',
      'தமிழ்': 'விருப்பத்தைத் தேர்ந்தெடுக்கவும்',
    },
    'Male': {'English': 'Male', 'தமிழ்': 'ஆண்'},
    'Female': {'English': 'Female', 'தமிழ்': 'பெண்'},
    'Other': {'English': 'Other', 'தமிழ்': 'மற்றவை'},
    'Contact details': {
      'English': 'Contact details',
      'தமிழ்': 'தொடர்பு விவரங்கள்',
    },
    'Contact email': {'English': 'Contact email', 'தமிழ்': 'மின்னஞ்சல் முகவரி'},
    'Your email': {'English': 'Your email', 'தமிழ்': 'உங்கள் மின்னஞ்சல்'},
    'Contact phone': {'English': 'Contact phone', 'தமிழ்': 'தொடர்பு எண்'},
    "Upload Your Aadhaar": {
      "English": "Upload Your Aadhaar",
      "தமிழ்": "உங்கள் ஆதாரை பதிவேற்றவும்",
    },
    "Front": {"English": "Front", "தமிழ்": "முன்"},
    "Back": {"English": "Back", "தமிழ்": "பின்"},
    "PleaseFillMandatoryFields": {
      "English": "Please fill all mandatory fields",
      "தமிழ்": "தயவுசெய்து அனைத்து கட்டாய புலங்களை நிரப்பவும்",
    },
    "Next": {"English": "Next", "தமிழ்": "அடுத்து"},
    "Pick Image from Gallery": {
      "English": "Pick Image from Gallery",
      "தமிழ்": "கேலரியில் இருந்து படத்தை தேர்ந்தெடுக்கவும்",
    },
    "Capture Image from Camera": {
      "English": "Capture Image from Camera",
      "தமிழ்": "கேமராவில் இருந்து படத்தைப் பிடிக்கவும்",
    },
    "Pick File (PDF, DOC, etc.)": {
      "English": "Pick File (PDF, PNG, JPG.)",
      "தமிழ்": "கோப்பைத் தேர்ந்தெடுக்கவும் (PDF, PNG,JPG போன்றவை)",
    },
    "Search...": {"English": "Search...", "தமிழ்": "தேடுங்கள்..."},
    "Complaint Information": {
      "English": "Complaint Information",
      "தமிழ்": "புகார் தகவல்",
    },
    "Complaint Details": {
      "English": "Complaint Details",
      "தமிழ்": "புகார் விவரங்கள்",
    },
    "Note : Please Fill All the Mandatory Fields": {
      "English": "Note : Please Fill All the Mandatory Fields",
      "தமிழ்": "குறிப்பு: அனைத்து கட்டாய புலங்களையும் நிரப்பவும்",
    },
    "Business Name": {"English": "Business Name", "தமிழ்": "நிறுவனம் பெயர்"},
    "Address": {"English": "Address", "தமிழ்": "முகவரி"},
    "District": {"English": "District", "தமிழ்": "மாவட்டம்"},
    "Select District": {
      "English": "Select District",
      "தமிழ்": "மாவட்டத்தைத் தேர்ந்தெடுக்கவும்",
    },
    "Pincode": {"English": "Pincode", "தமிழ்": "அஞ்சல் குறியீடு"},
    "Choose Type": {
      "English": "Choose Type",
      "தமிழ்": "வகையைத் தேர்ந்தெடுக்கவும்",
    },
    "Select Complaint Type": {
      "English": "Select Complaint Type",
      "தமிழ்": "புகார் வகையைத் தேர்ந்தெடுக்கவும்",
    },
    "Search complaint type...": {
      "English": "Search complaint type...",
      "தமிழ்": "புகார் வகையைத் தேடவும்...",
    },
    "Complaints": {"English": "Complaints", "தமிழ்": "புகார்கள்"},
    "Select Complaint": {
      "English": "Select Complaint",
      "தமிழ்": "புகாரைத் தேர்ந்தெடுக்கவும்",
    },
    "Search complaint...": {
      "English": "Search complaint...",
      "தமிழ்": "புகாரைத் தேடவும்...",
    },
    "Mentions The Cause": {
      "English": "Mentions The Cause",
      "தமிழ்": "காரணத்தை குறிப்பிடவும்",
    },
    "Cause": {"English": "Cause", "தமிழ்": "காரணம்"},
    "Upload Your Bills": {
      "English": "Upload Your Bills",
      "தமிழ்": "உங்கள் பில்களை பதிவேற்றவும்",
    },
    "Tap to upload files": {
      "English": "Tap to upload files",
      "தமிழ்": "கோப்புகளைப் பதிவேற்றத் தட்டவும்",
    },
    "Upload Your Bills Here": {
      "English": "Upload Your Bills Here",
      "தமிழ்": "உங்கள் பில்களை இங்கே பதிவேற்றவும்",
    },
    "Submit": {"English": "Submit", "தமிழ்": "சமர்ப்பிக்கவும்"},
    "Success!": {"English": "Success!", "தமிழ்": "வெற்றி!"},
    "Your request was received successfully,\nwe’ll get back to you within 48 hours.": {
      "English":
          "Your request was received successfully,\nwe’ll get back to you within 48 hours.",
      "தமிழ்":
          "உங்கள் கோரிக்கை வெற்றிகரமாக பெறப்பட்டது,\n48 மணி நேரத்திற்குள் உங்களை தொடர்புகொள்கிறோம்.",
    },
    "Back To Home": {
      "English": "Back To Home",
      "தமிழ்": "முகப்புக்கு திரும்பவும்",
    },
    "Track Your Ticket": {
      "English": "Track Your Ticket",
      "தமிழ்": "உங்கள் டிக்கெட்டை கண்காணிக்கவும்",
    },
    "Ticket ID": {"English": "Ticket ID", "தமிழ்": "டிக்கெட் ஐடி"},
    "View": {"English": "View", "தமிழ்": "பார்க்க"},
    "Ticket Info": {"English": "Ticket Info", "தமிழ்": "டிக்கெட் தகவல்"},
    "View History": {
      "English": "View History",
      "தமிழ்": "வரலாற்றைப் பார்க்கவும்",
    },
    "View Attachments": {
      "English": "View Attachments",
      "தமிழ்": "இணைப்புகளைப் பார்க்கவும்",
    },
    "Complaints Details": {
      "English": "Complaints Details",
      "தமிழ்": "புகார்களின் விவரங்கள்",
    },
    "Complaint On": {"English": "Complaint On", "தமிழ்": "புகார் தொடர்பான"},
    "Complaint Description": {
      "English": "Complaint Description",
      "தமிழ்": "புகாரின் விளக்கம்",
    },
    "Feedback": {"English": "Feedback", "தமிழ்": "கருத்து"},
    "Write your feedback here...": {
      "English": "Write your feedback here...",
      "தமிழ்": "உங்கள் கருத்தை இங்கே எழுதவும்...",
    },
    "Aadhar Attachment": {
      "English": "Aadhar Attachment",
      "தமிழ்": "ஆதார் இணைப்பு",
    },
    "Aadhar Front": {"English": "Aadhar Front", "தமிழ்": "ஆதார் முன்பக்கம்"},
    "Aadhar Back": {"English": "Aadhar Back", "தமிழ்": "ஆதார் பின்பக்கம்"},
    "Complaint Attachment": {
      "English": "Complaint Attachment",
      "தமிழ்": "புகார் இணைப்பு",
    },
    "Attachment": {"English": "Attachment", "தமிழ்": "இணைப்பு"},
    "My Tickets Tracks": {
      "English": "My Tickets Tracks",
      "தமிழ்": "என் டிக்கெட் கண்காணிப்புகள்",
    },
    "Progress tracking": {
      "English": "Progress tracking",
      "தமிழ்": "முன்னேற்ற கண்காணிப்பு",
    },
    "Query Received": {
      "English": "Query Received",
      "தமிழ்": "வினா பெறப்பட்டது",
    },
    "Feedbacks": {"English": "Feedbacks", "தமிழ்": "கருத்துக்கள்"},
    "Total Grievance": {
      "English": "Total Grievance",
      "தமிழ்": "மொத்த புகார்கள்",
    },
    "Solutions Provided": {
      "English": "Solutions Provided",
      "தமிழ்": "வழங்கப்பட்ட தீர்வுகள்",
    },
    "Move To Other Department": {
      "English": "Move To Other Department",
      "தமிழ்": "மற்ற துறைக்கு மாற்றவும்",
    },
    "In Progress": {
      "English": "In Progress",
      "தமிழ்": "நடந்து கொண்டிருக்கிறது",
    },
    "On Going": {"English": "On Going", "தமிழ்": "நடந்து கொண்டிருக்கிறது"},
    "Resolved": {"English": "Resolved", "தமிழ்": "தீர்க்கப்பட்டது"},
    "My Ticket": {"English": "My Ticket", "தமிழ்": "எனது டிக்கெட்"},
    "Profile": {"English": "Profile", "தமிழ்": "சுயவிவரம்"},
    "Update Profile": {
      "English": "Update Profile",
      "தமிழ்": "சுயவிவரத்தை புதுப்பிக்கவும்",
    },
    "Upload Your Relevant Attachment": {
      "English": "Upload Your Relevant Attachment",
      "தமிழ்": "உங்கள் தொடர்புடைய இணைப்பை பதிவேற்றவும்",
    },
    "Attachment 1": {"English": "Attachment 1", "தமிழ்": "இணைப்பு 1"},
    "Attachment 2": {"English": "Attachment 2", "தமிழ்": "இணைப்பு 2"},
    "Relevant Attachment": {
      "English": "Relevant Attachment",
      "தமிழ்": "தொடர்புடைய இணைப்பு",
    },
    "Pending": {"English": "Pending", "தமிழ்": "நிலுவையில்"},

    "Tickets": {"English": "Tickets", "தமிழ்": "டிக்கெட்டுகள்"},
    "Terms & Condition": {
      "English": "Terms & Condition",
      "தமிழ்": "விதிமுறைகள் மற்றும் நிபந்தனைகள்",
    },
    "Privacy Policy": {
      "English": "Privacy Policy",
      "தமிழ்": "தனியுரிமைக் கொள்கை",
    },
    "Moved Complaints": {
      "English": "Moved Complaints",
      "தமிழ்": "நகர்த்தப்பட்ட புகார்கள்",
    },
    "Rules & Regulation": {
      "English": "Rules & Regulation",
      "தமிழ்": "விதிமுறைகள் மற்றும் ஒழுங்குகள்",
    },
    "Taluk": {"English": "Taluk", "தமிழ்": "தாலுக்கு"},
    "Help": {"English": "Help", "தமிழ்": "உதவி"},
  };

  static String getTranslatedText(String key, String? language) {
    return _translations[key]?[language] ?? key;
  }
}
