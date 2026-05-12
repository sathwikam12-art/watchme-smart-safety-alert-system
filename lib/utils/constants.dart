// ignore_for_file: constant_identifier_names

// Constants used throughout the WatchMe application
// Centralized configuration for thresholds, colors, and default values
library;


const String APP_NAME = 'WatchMe';
const String APP_SUBTITLE = 'Smart Safety Alert System';

// ================== ACCELEROMETER CONSTANTS ==================
/// G-force threshold for danger detection (in g)
const double ACCELEROMETER_DANGER_THRESHOLD = 3.0;

/// Minimum duration (in seconds) to confirm danger
const double DANGER_CONFIRMATION_DURATION = 3.0;

// ================== NOISE DETECTION CONSTANTS ==================
/// Sound level threshold for scream detection (in dB)
const double NOISE_DANGER_THRESHOLD = 60.0;

// ================== ML THREAT DETECTION CONSTANTS ==================
/// Coefficients for ML-based threat score calculation
const double ML_G_FORCE_COEFFICIENT = 0.15347341;
const double ML_NOISE_COEFFICIENT = 0.72156281;
const double ML_VOICE_FLAG_COEFFICIENT = 0.00413054;
const double ML_BIAS = -58.14024445;

/// ML threat score threshold
const double ML_THREAT_THRESHOLD = 0.5;

// ================== LOCATION CONSTANTS ==================
/// Minimum accuracy in meters for location updates
const double LOCATION_MIN_ACCURACY = 100.0;

/// Update interval in seconds for location tracking
const int LOCATION_UPDATE_INTERVAL = 5;

// ================== STORAGE KEYS ==================
/// SharedPreferences key for login status
const String PREF_IS_LOGGED_IN = 'is_logged_in';

/// SharedPreferences key for user phone number
const String PREF_USER_PHONE = 'user_phone';

/// SharedPreferences key for emergency contacts
const String PREF_EMERGENCY_CONTACTS = 'emergency_contacts';

/// SharedPreferences key for alert history
const String PREF_ALERT_HISTORY = 'alert_history';

/// SharedPreferences key for SOS message template
const String PREF_SOS_MESSAGE = 'sos_message';

// ================== OTP CONSTANTS ==================
/// Simulated OTP for demo purposes
const String SIMULATED_OTP = '123456';

/// OTP validity duration in seconds
const int OTP_VALIDITY_DURATION = 300;

// ================== SMS & NOTIFICATION CONSTANTS ==================
/// Default SOS message template
const String DEFAULT_SOS_MESSAGE =
    '🚨 Emergency! I am in danger!\n📍 Location: ';

/// Alert confirmation message
const String ALERT_SENT_MESSAGE = '✅ Alert sent successfully!';

// ================== UI CONSTANTS ==================
/// Standard border radius
const double BORDER_RADIUS = 16.0;

/// Standard padding
const double STANDARD_PADDING = 16.0;

/// Standard icon size
const double ICON_SIZE = 32.0;

/// Large icon size for SOS button
const double LARGE_ICON_SIZE = 80.0;

// ================== COLORS (Dark Theme) ==================
/// Background color (Dark theme)
const int COLOR_BACKGROUND = 0xFF121212;

/// Surface color
const int COLOR_SURFACE = 0xFF1E1E1E;

/// Primary accent color
const int COLOR_PRIMARY = 0xFF1E88E5;

/// Success color (Safe status)
const int COLOR_SUCCESS = 0xFF4CAF50;

/// Danger/Error color (Alert status)
const int COLOR_DANGER = 0xFFE53935;

/// Warning color (Detecting danger)
const int COLOR_WARNING = 0xFFFFA726;

/// Text color
const int COLOR_TEXT = 0xFFFFFFFF;

/// Secondary text color
const int COLOR_TEXT_SECONDARY = 0xFFB0B0B0;

// ================== STATUS MESSAGES ==================
const String STATUS_SAFE = 'SAFE ✅';
const String STATUS_DETECTING = 'Detecting Danger...';
const String STATUS_DANGER = 'ML DETECTED DANGER 🚨';
const String STATUS_SCREAM = 'LOUD SCREAM DETECTED 🔊';

// ================== ERROR MESSAGES ==================
const String ERROR_PERMISSION_DENIED = 'Permission denied';
const String ERROR_LOCATION_UNAVAILABLE = 'Location unavailable';
const String ERROR_NO_CONTACTS = 'No emergency contacts added';
const String ERROR_INVALID_PHONE = 'Invalid phone number';

// ================== SUCCESS MESSAGES ==================
const String SUCCESS_CONTACT_ADDED = 'Contact added successfully';
const String SUCCESS_CONTACT_DELETED = 'Contact deleted successfully';
const String SUCCESS_LOGIN = 'Login successful';
const String SUCCESS_OTP_SENT = 'OTP sent to your phone';
