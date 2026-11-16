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
  const Project(this.title, this.tag, this.description, this.features,
      [this.link]);
}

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
    'Standalone Flutter desktop app for Windows that lets field users program '
        'RFID tags through a reliable native UI.',
    ['Read tag data and write custom data', 'Lock tags to prevent modification'],
  ),
  Project(
    'Notifii Track',
    'Android',
    'App for apartment package managers to log resident parcels in and out.',
    ['OCR-based parcel detail capture', 'Barcode scanning'],
    'https://play.google.com/store/apps/details?id=com.notifii.notifiiapp',
  ),
  Project(
    'OneHubPOS – Kiosk',
    'Android',
    'Secure, high-performance self-ordering kiosk app for restaurants.',
    ['Bluetooth & USB thermal printing', 'Multi-kiosk deployment'],
    'https://www.onehubpos.com/solutions/self-ordering-kiosk',
  ),
  Project(
    'OneHubPOS – KDS',
    'Android',
    'Kitchen Display System automating restaurant order processing with '
        'real-time updates and kiosk integration.',
    ['Room Database', 'Real-time order sync'],
    'https://www.onehubpos.com/solutions/kitchen-display-system',
  ),
  Project(
    'Notifii Connect',
    'Android',
    'Improves HOA and multifamily community communication via SMS, email and '
        'push notifications.',
    ['Firebase push notifications', 'Resident engagement'],
    'https://play.google.com/store/apps/details?id=com.notifii.notifiiconnectmanager',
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
