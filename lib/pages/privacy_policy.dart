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
        h4 {
            font-family: 'Lato', sans-serif;
            font-weight: 700;
            color: #653d18;
            margin-top: 20px;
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
        .last-updated {
            color: #554336;
            font-style: italic;
            margin-bottom: 20px;
            font-weight: 300;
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
        <p class="last-updated">Last updated: December 26, 2026</p>

        <p><strong>App:</strong> Bhagavad Gita: Hindi, EN &amp; AI (Package ID: <code>com.gita</code>)<br>
        <strong>Developer / Publisher:</strong> JoiAmore (Lead Developer: Ravi Kovind)<br>
        <strong>Contact Email:</strong> <a href="mailto:hey.ravikovind@gmail.com">hey.ravikovind@gmail.com</a><br>
        <strong>Website:</strong> <a href="https://shrimadbhagavadgita.web.app/" target="_blank" rel="noopener">https://shrimadbhagavadgita.web.app/</a></p>

        <p>This Privacy Policy explains how <strong>JoiAmore</strong> (developer <strong>Ravi Kovind</strong>) collects, uses, and protects your information when you use <strong>Bhagavad Gita: Hindi, EN &amp; AI</strong> (<code>com.gita</code>). It also outlines your privacy rights and how the law protects you.</p>

        <p>By using our Service, you agree to the collection and use of information as described in this Privacy Policy.</p>

        <h2>Interpretation and Definitions</h2>

        <h3>Interpretation</h3>
        <p>The words whose initial letters are capitalized have meanings defined under the following conditions. The following definitions shall have the same meaning regardless of whether they appear in singular or in plural.</p>

        <h3>Definitions</h3>
        <p>For the purposes of this Privacy Policy:</p>
        <ul>
            <li><strong>Application</strong> refers to <strong>Bhagavad Gita: Hindi, EN &amp; AI</strong> (Android package <code>com.gita</code>), the software program provided by the Company.</li>
            <li><strong>Company</strong> (referred to as either "the Company", "We", "Us" or "Our" in this Agreement) refers to <strong>JoiAmore</strong>, operated by lead developer <strong>Ravi Kovind</strong>, the Google Play developer account publishing <strong>Bhagavad Gita: Hindi, EN &amp; AI</strong> (<code>com.gita</code>).</li>
            <li><strong>Country</strong> refers to: Karnataka, India</li>
            <li><strong>Device</strong> means any device that can access the Service such as a computer, a cell phone or a digital tablet.</li>
            <li><strong>Service</strong> refers to the Application or the Website or both.</li>
            <li><strong>Service Provider</strong> means any natural or legal person who processes the data on behalf of the Company. It refers to third-party companies or individuals employed by the Company to facilitate the Service, to provide the Service on behalf of the Company, to perform services related to the Service or to assist the Company in analyzing how the Service is used.</li>
            <li><strong>Website</strong> refers to <strong>Bhagavad Gita: Hindi, EN &amp; AI</strong>, accessible from <a href="https://shrimadbhagavadgita.web.app/" target="_blank" rel="noopener">https://shrimadbhagavadgita.web.app/</a></li>
            <li><strong>You</strong> means the individual accessing or using the Service, or the company, or other legal entity on behalf of which such individual is accessing or using the Service, as applicable.</li>
        </ul>

        <h2>Information Collection and Use</h2>

        <h3>Personal Data</h3>
        <p><strong>We do not collect any personally identifiable information from users of our Service.</strong> We do not ask for, access, or store any personal data such as names, email addresses, phone numbers, or any other information that can be used to identify you.</p>

        <h3>Firebase Crashlytics</h3>
        <p>We use Firebase Crashlytics, a crash reporting service provided by Google LLC, to help us identify and fix technical issues and improve the stability of our Application.</p>

        <p>Firebase Crashlytics automatically collects the following technical information when the app crashes or encounters an error:</p>

        <ul>
            <li>Crash reports and stack traces</li>
            <li>Device model and operating system version</li>
            <li>App version and build number</li>
            <li>Timestamp of the crash</li>
            <li>Device state information at the time of crash (such as available memory and storage)</li>
            <li>A randomly generated installation UUID to track crashes from the same device</li>
        </ul>

        <p><strong>Important:</strong> This data is collected solely for technical diagnostics and app stability purposes. It does not include any personally identifiable information and cannot be used to identify you as an individual.</p>

        <p>The crash data is transmitted to and stored by Google on servers that may be located worldwide, including in the United States. Google processes this information on our behalf to help us analyze and fix technical issues.</p>

        <p>For more information on how Google handles crash data, please visit <a href="https://firebase.google.com/support/privacy" target="_blank" rel="noopener">Firebase Privacy and Security</a>.</p>

        <h3>Data Retention</h3>
        <p>Crash reports and diagnostic data collected by Firebase Crashlytics are retained for 90 days, after which they are automatically deleted from Google's servers. This data is used solely to improve the stability and performance of our Application.</p>

        <h3>On-Device AI &amp; Retrieval-Augmented Generation (RAG)</h3>
        <p>The Application includes <strong>Gita AI</strong>, a conversational assistant powered by local Retrieval-Augmented Generation (RAG) over Bhagavad Gita verses and commentaries.</p>
        <ul>
            <li><strong>Local Processing:</strong> Verse retrieval (BM25/vector search), AI inference, conversation history, and cached answers run and are stored locally on your Device. Your questions and AI conversations are never sent to our servers.</li>
            <li><strong>Optional Model Downloads:</strong> If you choose to download an on-device AI model, the model weights are fetched directly from third-party model hosts (such as Hugging Face). Those downloads are subject to the respective host's privacy policy and terms.</li>
            <li><strong>Web Platform:</strong> On the Web version, Gita AI uses local scripture retrieval without sending your queries to external AI APIs.</li>
        </ul>

        <h3>Voice Input &amp; Text-to-Speech (Audio)</h3>
        <p>Voice input (speech-to-text) and Read Aloud (text-to-speech) use your Device or browser's native operating system speech services. Microphone permission is optional and only requested when you choose to speak a question. We do not record, store, or upload your voice audio.</p>

        <h3>Third-Party Services</h3>
        <p>Apart from Firebase Crashlytics for crash reporting (and optional third-party model file downloads you initiate for on-device AI), we do not use any other third-party services that collect, monitor, or analyze user data.</p>

        <h2>Children's Privacy</h2>
        <p>Our Service does not address anyone under the age of 13. We do not knowingly collect any information from anyone under the age of 13. Since we do not collect personal data, there is no personally identifiable information that could be inadvertently collected from children.</p>

        <h2>Data Security</h2>
        <p>Since we do not collect any personal data, there is no personally identifiable information stored or transmitted by our Service. The technical crash data collected by Firebase Crashlytics is secured by Google's infrastructure and security measures.</p>

        <h2>Your Privacy Rights</h2>
        <p>Since we do not collect any personally identifiable information, there is no personal data for you to access, modify, or delete. The crash diagnostic data collected by Firebase Crashlytics is anonymous and cannot be linked to any individual user.</p>

        <h2>Links to Other Websites</h2>
        <p>Our Service may contain links to other websites that are not operated by Us. If You click on a third party link, You will be directed to that third party's site. We strongly advise You to review the Privacy Policy of every site You visit.</p>

        <p>We have no control over and assume no responsibility for the content, privacy policies or practices of any third party sites or services.</p>

        <h2>Changes to this Privacy Policy</h2>
        <p>We may update Our Privacy Policy from time to time. We will notify You of any changes by posting the new Privacy Policy on this page and updating the "Last updated" date at the top of this Privacy Policy.</p>

        <p>You are advised to review this Privacy Policy periodically for any changes. Changes to this Privacy Policy are effective when they are posted on this page.</p>

        <h2>Contact Us</h2>
        <p>If you have any questions about this Privacy Policy for <strong>Bhagavad Gita: Hindi, EN &amp; AI</strong> (<code>com.gita</code>), you can contact <strong>JoiAmore / Ravi Kovind</strong>:</p>

        <ul>
            <li><strong>Developer / Publisher:</strong> JoiAmore (Ravi Kovind)</li>
            <li><strong>Email:</strong> <a href="mailto:hey.ravikovind@gmail.com">hey.ravikovind@gmail.com</a></li>
            <li><strong>Website:</strong> <a href="https://shrimadbhagavadgita.web.app/" target="_blank" rel="noopener">https://shrimadbhagavadgita.web.app/</a></li>
            <li><strong>Location:</strong> Karnataka, India</li>
        </ul>
    </div>
</body>
</html>
""";

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            AppLocalizations.of(context)?.privacyPolicy ?? "Privacy Policy"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        physics: const BouncingScrollPhysics(),
        children: [
          HtmlWidget(
            html,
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
