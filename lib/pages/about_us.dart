import 'package:material_ui/material_ui.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:gita/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

const html = """
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link href="https://fonts.googleapis.com/css2?family=Lato:wght@300;400;700;900&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Lato', sans-serif;
            line-height: 1.6;
            color: #231a13;
            max-width: 900px;
            margin: 0 auto;
            padding: 20px;
            background-color: #fff8f5;
        }
        .container {
            background-color: #ffffff;
            padding: 40px;
            border-radius: 12px;
            box-shadow: 0 2px 8px rgba(143, 78, 0, 0.1);
        }
        h1 {
            font-family: 'Lato', sans-serif;
            font-weight: 900;
            color: #8f4e00;
            border-bottom: 3px solid #8f4e00;
            padding-bottom: 10px;
            margin-bottom: 20px;
            text-align: center;
        }
        h2 {
            font-family: 'Lato', sans-serif;
            font-weight: 700;
            color: #6d3a00;
            margin-top: 30px;
            margin-bottom: 15px;
        }
        h3 {
            font-family: 'Lato', sans-serif;
            font-weight: 700;
            color: #81552d;
            margin-top: 25px;
            margin-bottom: 10px;
        }
        p {
            margin-bottom: 15px;
            color: #231a13;
        }
        ul {
            margin-bottom: 15px;
            padding-left: 25px;
        }
        li {
            margin-bottom: 10px;
            color: #231a13;
        }
        strong {
            font-weight: 700;
            color: #8f4e00;
        }
        a {
            color: #8f4e00;
            text-decoration: none;
            font-weight: 700;
        }
        a:hover {
            text-decoration: underline;
            color: #6d3a00;
        }
        .sanskrit-title {
            font-size: 2em;
            text-align: center;
            color: #8f4e00;
            margin: 20px 0;
            justify-content: center;
            align-items: center;
            display: flex;
        }
        .subtitle {
            text-align: center;
            color: #81552d;
            font-size: 1.2em;
            margin-bottom: 30px;
        }
        .team-member {
            background-color: #fff8f5;
            padding: 20px;
            border-radius: 8px;
            margin-bottom: 20px;
            border-left: 4px solid #8f4e00;
        }
        .team-member h3 {
            margin-top: 0;
        }
        .footer {
            text-align: center;
            margin-top: 40px;
            padding-top: 20px;
            border-top: 2px solid #8f4e00;
        }
        @media (max-width: 768px) {
            body {
                padding: 10px;
            }
            .container {
                padding: 20px;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <h1 class="sanskrit-title">ॐ [श्रीमद् भगवद् गीता] ॐ</h1>
        <h2 class="subtitle">Gita - The Song of The Lord</h2>

        <h2>About the Bhagavad Gita</h2>
        <p>The Bhagavad Gita (Sanskrit: भगवद्गीता, lit. "The Song of God"), often referred to as the Gita, is a 701-verse Hindu scripture that is part of the epic Mahabharata (chapters 23–40 of Bhishma Parva), dated to the second century BCE.</p>

        <p>It is considered to be one of the main holy scriptures for Hinduism. The Gita is set in a narrative framework of a dialogue between Pandava prince Arjuna and his guide and charioteer Lord Krishna. At the start of the Dharma Yuddha (righteous war) between Pandavas and Kauravas, Arjuna is filled with moral dilemma and despair about the violence and death the war will cause.</p>

        <p>He wonders if he should renounce and seeks Krishna's counsel, whose answers and discourse constitute the Bhagavad Gita. Krishna counsels Arjuna to "fulfill his Kshatriya (warrior) duty to uphold the Dharma" through "selfless action".</p>

        <h2>About This Application</h2>
        <p>Bhagavad Gita: Hindi & English is a free, educational mobile and web application designed to make this sacred scripture accessible to everyone. Our mission is to provide an authentic, easy-to-read, and comprehensive digital version of the Bhagavad Gita.</p>

        <h3>Features</h3>
        <ul>
            <li><strong>Complete Text:</strong> All 18 chapters and 701 verses of the Bhagavad Gita</li>
            <li><strong>Multiple Languages:</strong> Sanskrit verses with Hindi and English translations</li>
            <li><strong>Commentary:</strong> Detailed explanations and interpretations of the verses</li>
            <li><strong>Search Functionality:</strong> Easily find specific verses or topics</li>
            <li><strong>Bookmarks:</strong> Save your favorite verses for quick access</li>
            <li><strong>Customization:</strong> Adjust font sizes and themes for comfortable reading</li>
            <li><strong>Offline Access:</strong> Read the Gita anytime, anywhere without internet</li>
            <li><strong>Gita AI (Local RAG):</strong> Ask questions and get verse-grounded answers with optional on-device AI models</li>
            <li><strong>Voice &amp; Audio:</strong> Speak questions or listen to verses with native speech support</li>
            <li><strong>Free &amp; Open Source:</strong> No ads, no subscriptions, open-source under the MIT License</li>
        </ul>

        <h2>Development Team</h2>

        <div class="team-member">
            <h3>Pt. Prashant Tripathi</h3>
            <p><strong>Role:</strong> API & Data Provider</p>
            <p>प्रशांत त्रिपाठी<br>
            Programmer • Developer • Designer • Learner<br>
            Working at: TCS<br>
            Experience Level: 6+ years<br>
            Interested in: Technology, Sarcasm, Knowledge</p>
            <p><strong>Special Thanks:</strong> For sharing the Bhagavad Gita API DATA that powers this application.</p>
            <p>Contact: <a href="https://github.com/ptprashanttripathi" target="_blank">Pt Prashant Tripathi</a></p>
        </div>

        <div class="team-member">
            <h3>Ravi Kovind</h3>
            <p><strong>Role:</strong> Lead Developer</p>
            <p>NIT Allahabad Graduate (2021)<br>
            Developer • Designer • Learner<br>
            Working in: E-Commerce Startup<br>
            Experience Level: 4+ years<br>
            Interested in: Technology, Startups, Businesses, Mobile Application Development</p>
            <p>Contact: <a href="https://ravikovind.github.io" target="_blank">Ravi Kovind</a></p>
        </div>

        <h2>Platform Availability</h2>
        <ul>
            <li><strong>Android:</strong> <a href="https://play.google.com/store/apps/details?id=com.gita" target="_blank">Google Play Store</a> (phones, tablets, and Android TV)</li>
            <li><strong>Web:</strong> Accessible at <a href="https://shrimadbhagavadgita.web.app" target="_blank">shrimadbhagavadgita.web.app</a></li>
            <li><strong>Linux:</strong> <a href="https://snapcraft.io/gita" target="_blank">Snap Store (gita)</a> &amp; <a href="https://github.com/ravikovind/gita/releases/latest/download/gita-linux-x64.tar.gz" target="_blank">Direct tarball</a></li>
            <li><strong>Windows:</strong> <a href="https://github.com/ravikovind/gita/releases/latest/download/gita-windows-x64.zip" target="_blank">GitHub Releases (gita-windows-x64.zip)</a></li>
            <li><strong>macOS (14.0+):</strong> <a href="https://github.com/ravikovind/gita/releases/latest/download/gita-macos.zip" target="_blank">GitHub Releases (gita-macos.zip, unsigned)</a></li>
            <li><strong>iOS &amp; iPadOS:</strong> Coming Soon</li>
        </ul>

        <h2>Data Source &amp; Acknowledgment</h2>
        <p>The content in this application is sourced from Pt. Prashant Tripathi's comprehensive Bhagavad Gita API. We express our deepest gratitude for making this sacred knowledge freely available to developers and the public.</p>

        <h2>Open Source &amp; Contribution</h2>
        <p><strong>Bhagavad Gita: Hindi &amp; English is an open-source project</strong> released under the <strong>MIT License</strong>. We believe in the power of open collaboration—you can explore the source code, report issues, or contribute via pull requests on GitHub.</p>
        <p><strong>GitHub Repository:</strong> <a href="https://github.com/ravikovind/gita" target="_blank">github.com/ravikovind/gita</a></p>
        <p>Contact us at: <a href="mailto:hey.ravikovind@gmail.com">hey.ravikovind@gmail.com</a></p>

        <h2>Our Mission</h2>
        <p>Our goal is to preserve and share the timeless wisdom of the Bhagavad Gita with the modern world. We strive to make this ancient scripture accessible, understandable, and relevant to people from all walks of life.</p>

        <div class="footer">
            <p><strong>Crafted with ❤️ in India 🇮🇳</strong></p>
            <p class="sanskrit-title">ॐ [श्रीमद् भगवद् गीता] ॐ</p>
            <p class="subtitle">© 2026 Bhagavad Gita: Hindi & English</p>
        </div>
    </div>
</body>
</html>
""";

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)?.about ?? "About"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        physics: const BouncingScrollPhysics(),
        children: [
          HtmlWidget(
            html,
            customStylesBuilder: (element) {
              if (element.className == 'sanskrit-title') {
                return {'text-align': 'center'};
              } else if (element.className == 'subtitle') {
                return {'text-align': 'center'};
              }
              return {};
            },
            onTapUrl: (url) {
              try {
                final uri = Uri.tryParse(url);
                if (uri == null) return false;
                launchUrl(uri);
                return true;
              } catch (_) {
                return false;
              }
            },
          ),
        ],
      ),
    );
  }
}
