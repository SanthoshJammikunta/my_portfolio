# Santhosh Jammikunta · Portfolio

**Android & Flutter Developer.** This is my personal portfolio site, built entirely in Flutter for the web.

🌐 **Live:** https://charming-smakager-427191.netlify.app &nbsp;·&nbsp; 💼 [LinkedIn](https://www.linkedin.com/in/santhosh-kumarrr/) &nbsp;·&nbsp; 🐙 [GitHub](https://github.com/SanthoshJammikunta)

![Home page](docs/screenshots/home.png)

## About me

I'm a mobile engineer with **4+ years of experience** building Android and Flutter apps, from payment-enabled POS kiosks to RFID field tools for **Kavach 4.0**, Indian Railways' train collision-avoidance system.

Right now I'm a **Software Development Manager at Soulfide Solutions**. I lead a team building the Windows and Android applications for Kavach 4.0, and I built RFID read/write on the Android handhelds that field staff use to capture data on site.

Before that:

- **Senior Android Developer at DevRabbit IT Solutions (2023–2025):** built UIs in Jetpack Compose, set up real-time order updates with RabbitMQ, and added PCI-compliant in-app payments with CardConnect's CardPointe Gateway.
- **Junior Android Developer at Infosys (2022):** added unit tests across the project, which cut manual testing time by 80%.

I care about clean architecture, modern Android development and shipping software people can rely on. Outside work I've solved 100+ LeetCode problems and built a smart-home IoT app that controls devices from a phone.

### What I work with

| Area | Tools |
| --- | --- |
| Languages | Kotlin, Java, Dart, Python, JavaScript |
| Android | Jetpack Compose, MVVM, Clean Architecture, Dagger Hilt, Coroutines, Room, Retrofit |
| Flutter | Flutter, Flutter Bloc, Flutter Desktop (Windows) |
| Backend & tools | Firebase, REST APIs, Spring Boot, Node.js, Git, CI/CD, Jenkins, unit testing |

## Projects on the site

![Projects page](docs/screenshots/projects.png)

- **Tag Programmer** (Flutter, Windows): programs RAIN RFID tags through CAEN skID7, CAEN fIDo and Rugtek i1 UHF readers. It reads tags, writes custom data and locks tags.
- **Notifii Track** (Android): lets apartment package managers log parcels in and out, with OCR and barcode scanning.
- **OneHubPOS Kiosk** (Android): a self-ordering kiosk for restaurants, with Bluetooth and USB thermal printing.
- **OneHubPOS KDS** (Android): a kitchen display system with real-time order sync.
- **Notifii Connect** (Android): community messaging by SMS, email and push notifications.
- **Easy Notes** (personal): turns text in photos into notes.

Each project card shows screenshots, and clicking it opens a swipeable gallery with notes on every image.

## The site

<p>
  <img src="docs/screenshots/work.png" alt="Experience page" width="68%">
  &nbsp;
  <img src="docs/screenshots/mobile_home.png" alt="Home page on a phone" width="26%">
</p>

- An animated splash intro with my photo
- A page for each section: `/work`, `/skills`, `/projects`, `/background` and `/contact`
- Project galleries you can move through by swiping, with the arrow keys or with the on-screen arrows
- Works on phones; heavy effects are turned off on small screens so it loads fast
- A light, all-white design, with Inter, Space Grotesk and JetBrains Mono fonts

**Built with:** Flutter (web, WebAssembly build), Material 3, `google_fonts` and `url_launcher`. It's hosted on Netlify.

## Run it locally

```bash
flutter pub get
flutter run -d chrome
```

To make a production build and serve it:

```bash
flutter build web --release --wasm --no-source-maps
python tool/serve.py   # serves build/web on http://localhost:8081
```

To deploy, upload `build/web` to Netlify. `web/_redirects` makes page URLs like `/projects` open directly, and `web/_headers` sets the headers the WebAssembly build needs.

## Contact

Open to Android and Flutter roles. You can email me at **jammikunta.santhosh@gmail.com** or message me on [LinkedIn](https://www.linkedin.com/in/santhosh-kumarrr/).
