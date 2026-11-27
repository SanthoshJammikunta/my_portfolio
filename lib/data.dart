// All portfolio content, taken from the resume.

class Job {
  final String company, role, period;
  final List<String> points;
  const Job(this.company, this.role, this.period, this.points);
}

class Project {
  final String title, tag, description;
  final List<String> features;
  final String? link;

  /// Screenshot asset paths shown on the card and in the gallery.
  final List<String> shots;

  /// True for tall phone screenshots, false for wide images.
  final bool phoneShots;

  /// True for product photos on white (hardware): the card shows the first
  /// two side by side instead of a cropped cover.
  final bool deviceShots;

  /// Optional (title, explanation, link) shown under each image in the
  /// gallery. A caption's link replaces the project link on that image.
  final List<(String, String, String?)> captions;

  /// Label for the card's gallery chip, e.g. "View 4 screens".
  final String shotsLabel;
  const Project(this.title, this.tag, this.description, this.features,
      {this.link,
      this.shots = const [],
      this.phoneShots = false,
      this.deviceShots = false,
      this.captions = const [],
      this.shotsLabel = 'screens'});
}

const _shots = 'assets/images/projects';
const _caen = 'https://www.caenrfid.com/en/caen-rfid-products/readers/';
const _i1 = 'https://www.rugtek.com/product/i1-uhf-rfid-reader/';

const name = 'Santhosh Jammikunta';
const title = 'Android & Flutter Developer';
const email = 'jammikunta.santhosh@gmail.com';
const phone = '+91 7032664816';
const linkedin = 'https://www.linkedin.com/in/santhosh-kumarrr/';
const github = 'https://github.com/SanthoshJammikunta';
const summary =
    'Mobile engineer with 4+ years of experience building Android and Flutter '
    'apps: from payment-enabled POS kiosks to RFID field tools for Kavach 4.0, '
    'Indian Railways\' train collision-avoidance system. I care about clean '
    'architecture, modern Android development and shipping reliable software.';

const stats = [
  ('4+', 'Years experience'),
  ('6', 'Projects built'),
  ('100+', 'LeetCode problems'),
  ('80%', 'Less manual testing'),
];

const jobs = [
  Job('Soulfide Solutions', 'Software Development Manager', 'Sep 2025 – Present', [
    'Leading a team building Windows and Android applications for Kavach 4.0, '
        'Indian Railways\' train collision-avoidance system.',
    'Implemented RFID read/write on Android handheld devices used by field '
        'personnel for real-time on-site data capture.',
  ]),
  Job('DevRabbit IT Solutions', 'Senior Android Developer', 'Feb 2023 – Feb 2025', [
    'Built UIs with Jetpack Compose, speeding up the development process.',
    'Integrated RabbitMQ for asynchronous, real-time order updates between '
        'server and app.',
    'Integrated CardConnect\'s CardPointe Gateway for secure, PCI-compliant '
        'in-app payments.',
    'Built a PoC comparing OCR libraries, including Firebase ML Kit.',
  ]),
  Job('Infosys', 'Junior Android Developer', 'Feb 2022 – Dec 2022', [
    'Integrated unit tests across the project, reducing manual testing time by 80%.',
    'Applied Data Binding across 50+ locations, improving code quality and robustness.',
  ]),
];

const languages = ['Kotlin', 'Java', 'Dart', 'Python', 'JavaScript'];
const skillGroups = {
  'Android': [
    'Jetpack Compose', 'MVVM', 'Clean Architecture', 'Dagger Hilt',
    'Coroutines', 'Room Database', 'Retrofit', 'Modern Android Development',
  ],
  'Flutter': ['Flutter', 'Flutter Bloc', 'Flutter Desktop (Windows)', 'Dart'],
  'Backend & Tools': [
    'Firebase', 'REST API', 'Spring Boot', 'Node.js', 'Git', 'CI/CD',
    'Jenkins', 'Unit Testing',
  ],
};

const projects = [
  Project(
    'Tag Programmer',
    'Flutter · Windows',
    'Flutter desktop app for Windows that programs RAIN RFID tags through '
        'CAEN and Rugtek UHF readers.',
    [
      'Read tag data and write custom data',
      'Lock tags to prevent modification',
      'CAEN skID7, fIDo & Rugtek i1',
    ],
    link: _caen,
    deviceShots: true,
    shotsLabel: 'readers',
    shots: [
      '$_shots/reader_skid7_1.jpg',
      '$_shots/reader_fido_1.jpg',
      '$_shots/reader_i1_1.jpg',
      '$_shots/reader_skid7_2.jpg',
      '$_shots/reader_fido_2.jpg',
      '$_shots/reader_i1_2.jpg',
    ],
    captions: [
      (
        'CAEN skID7 (R1287I) · pocket reader',
        'A pocket-size RAIN RFID (UHF) reader with a built-in antenna for '
            'medium-range reads. Tag Programmer talks to it over USB-C or '
            'Bluetooth (BLE and classic), so a field user can read a tag, '
            'write custom data and lock it straight from the Windows app.',
        'https://www.caenrfid.com/en/products/skid7-r1287i/',
      ),
      (
        'CAEN fIDo (R1307I) · long-range sled',
        'A pistol-grip sled reader for long-range reads, with a 5200 mAh '
            'battery that also wirelessly charges a mounted phone. It connects '
            'over Bluetooth, which suits field work where tags are out of '
            'arm\'s reach.',
        'https://www.caenrfid.com/en/products/fido-r1307i/',
      ),
      (
        'Rugtek i1 · Android handheld · now working on',
        'The reader I\'m working with right now: a rugged Android 11 handheld '
            'with the UHF RFID reader built in, so there\'s no separate reader '
            'to pair. It reads tags from over 15 m at 900+ tags per second, '
            'and adds a 6" screen and a barcode scanner.',
        _i1,
      ),
      (
        'Why these readers',
        'All three are built on the Impinj E710 chip: fast reads even with '
            'many tags close together, and the same RAIN RFID (EPC Gen2) '
            'commands. So one programming flow (connect, read the EPC and '
            'memory, write, lock) carries across every reader.',
        null,
      ),
      (
        'In the field',
        'skID7 for quick close-range encoding at a desk or counter, fIDo when '
            'the user needs range and an all-day battery, and the i1 when the '
            'whole job should run on one rugged device.',
        null,
      ),
      (
        'Rugtek i1 · built for site work',
        'IP67 sealed, survives 1.2 m drops, and runs on a swappable 5000 mAh '
            'battery, with 4G, dual-band Wi-Fi, Bluetooth 5.0 and GPS for '
            'syncing tag data from the field.',
        _i1,
      ),
    ],
  ),
  Project(
    'Notifii Track',
    'Android',
    'App for apartment package managers to log resident parcels in and out.',
    ['OCR-based parcel detail capture', 'Barcode scanning'],
    link: 'https://play.google.com/store/apps/details?id=com.notifii.notifiiapp',
    phoneShots: true,
    shots: [
      '$_shots/track_1.jpg',
      '$_shots/track_2.jpg',
      '$_shots/track_3.jpg',
      '$_shots/track_4.jpg',
    ],
  ),
  Project(
    'OneHubPOS – Kiosk',
    'Android',
    'Secure, high-performance self-ordering kiosk app for restaurants.',
    ['Bluetooth & USB thermal printing', 'Multi-kiosk deployment'],
    link: 'https://www.onehubpos.com/solutions/self-ordering-kiosk',
    shots: [
      '$_shots/kiosk_0.webp',
      '$_shots/kiosk_1.webp',
      '$_shots/kiosk_2.webp',
      '$_shots/kiosk_3.webp',
    ],
  ),
  Project(
    'OneHubPOS – KDS',
    'Android',
    'Kitchen Display System automating restaurant order processing with '
        'real-time updates and kiosk integration.',
    ['Room Database', 'Real-time order sync'],
    link: 'https://www.onehubpos.com/solutions/kitchen-display-system',
    shots: [
      '$_shots/kds_0.webp',
      '$_shots/kds_1.webp',
      '$_shots/kds_2.webp',
      '$_shots/kds_3.webp',
    ],
  ),
  Project(
    'Notifii Connect',
    'Android',
    'Improves HOA and multifamily community communication via SMS, email and '
        'push notifications.',
    ['Firebase push notifications', 'Resident engagement'],
    link:
        'https://play.google.com/store/apps/details?id=com.notifii.notifiiconnectmanager',
    phoneShots: true,
    shots: [
      '$_shots/connect_1.jpg',
      '$_shots/connect_2.jpg',
      '$_shots/connect_3.jpg',
      '$_shots/connect_4.jpg',
    ],
  ),
  Project(
    'Easy Notes',
    'Personal',
    'Extracts text from images and saves it as notes to a remote database.',
    ['Text recognition', 'Built-in image cropping'],
  ),
];

const achievements = [
  'Developed a Smart-Home IoT application to control electronic devices via phone.',
  'Competitive programmer: solved 100+ problems on LeetCode.',
];
