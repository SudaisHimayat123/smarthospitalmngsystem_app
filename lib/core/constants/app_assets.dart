/// App Assets Constants
/// Centralized asset paths for images, icons, and animations.
/// Uses URL-based images from Unsplash for realistic dummy data (no local files needed).
library;

class AppAssets {
  AppAssets._();

  // ─── Local Asset Paths ────────────────────────────────────────────────────
  // These will be used once assets are added to assets/ directories
  // static const String logo = 'assets/images/logo.png';
  // static const String hospitalIllustration = 'assets/images/hospital_illustration.png';

  // ─── Doctor Avatar URLs (Realistic dummy data from public API) ────────────
  static const List<String> doctorMaleAvatars = [
    'https://randomuser.me/api/portraits/men/32.jpg',
    'https://randomuser.me/api/portraits/men/45.jpg',
    'https://randomuser.me/api/portraits/men/67.jpg',
    'https://randomuser.me/api/portraits/men/12.jpg',
    'https://randomuser.me/api/portraits/men/23.jpg',
    'https://randomuser.me/api/portraits/men/55.jpg',
    'https://randomuser.me/api/portraits/men/71.jpg',
    'https://randomuser.me/api/portraits/men/38.jpg',
    'https://randomuser.me/api/portraits/men/44.jpg',
    'https://randomuser.me/api/portraits/men/8.jpg',
  ];

  static const List<String> doctorFemaleAvatars = [
    'https://randomuser.me/api/portraits/women/44.jpg',
    'https://randomuser.me/api/portraits/women/33.jpg',
    'https://randomuser.me/api/portraits/women/68.jpg',
    'https://randomuser.me/api/portraits/women/17.jpg',
    'https://randomuser.me/api/portraits/women/55.jpg',
    'https://randomuser.me/api/portraits/women/72.jpg',
    'https://randomuser.me/api/portraits/women/29.jpg',
    'https://randomuser.me/api/portraits/women/41.jpg',
    'https://randomuser.me/api/portraits/women/60.jpg',
    'https://randomuser.me/api/portraits/women/15.jpg',
  ];

  static const List<String> patientMaleAvatars = [
    'https://randomuser.me/api/portraits/men/1.jpg',
    'https://randomuser.me/api/portraits/men/2.jpg',
    'https://randomuser.me/api/portraits/men/3.jpg',
    'https://randomuser.me/api/portraits/men/4.jpg',
    'https://randomuser.me/api/portraits/men/5.jpg',
    'https://randomuser.me/api/portraits/men/6.jpg',
    'https://randomuser.me/api/portraits/men/7.jpg',
    'https://randomuser.me/api/portraits/men/9.jpg',
    'https://randomuser.me/api/portraits/men/10.jpg',
    'https://randomuser.me/api/portraits/men/11.jpg',
  ];

  static const List<String> patientFemaleAvatars = [
    'https://randomuser.me/api/portraits/women/1.jpg',
    'https://randomuser.me/api/portraits/women/2.jpg',
    'https://randomuser.me/api/portraits/women/3.jpg',
    'https://randomuser.me/api/portraits/women/4.jpg',
    'https://randomuser.me/api/portraits/women/5.jpg',
    'https://randomuser.me/api/portraits/women/6.jpg',
    'https://randomuser.me/api/portraits/women/7.jpg',
    'https://randomuser.me/api/portraits/women/8.jpg',
    'https://randomuser.me/api/portraits/women/9.jpg',
    'https://randomuser.me/api/portraits/women/10.jpg',
  ];

  // ─── Department Icons (Material Icons names, not assets) ──────────────────
  // Used as reference for department display; actual icons use Icons.* class

  // ─── Placeholder / Fallback ───────────────────────────────────────────────
  static const String placeholderAvatar =
      'https://ui-avatars.com/api/?background=1565C0&color=fff&size=200';

  static const String hospitalBanner =
      'https://images.unsplash.com/photo-1586773860418-d37222d8fce3?w=800&q=80';

  static const String welcomeIllustration =
      'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=600&q=80';

  static const String aboutHospital =
      'https://images.unsplash.com/photo-1519494026892-80bbd2d6fd0d?w=800&q=80';
}
