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

        <p>Welcome to <strong>Bhagavad Gita: Hindi, EN &amp; AI</strong> (<code>com.gita</code>), published by <strong>JoiAmore</strong> (Lead Developer: <strong>Ravi Kovind</strong>). By accessing or using our Service, you agree to be bound by these Terms and Conditions. Please read them carefully.</p>

        <h2>Acceptance of Terms</h2>
        <p>By downloading, installing, or using the Bhagavad Gita application, you accept and agree to be bound by these Terms and Conditions. If you do not agree with any part of these terms, you should not use our Service.</p>

        <h2>Description of Service</h2>
        <p>Bhagavad Gita: Hindi & English is a free educational application that provides access to the sacred text of the Bhagavad Gita in both Hindi and English languages. The app includes:</p>
        <ul>
            <li>All 18 chapters of the Bhagavad Gita</li>
            <li>Verses in Sanskrit, Hindi, and English</li>
            <li>Translation and commentary</li>
            <li>Search and bookmark functionality</li>
            <li>Reading preferences and customization options</li>
            <li><strong>Gita AI:</strong> Conversational Q&amp;A powered by local Retrieval-Augmented Generation (RAG) and optional on-device AI models</li>
            <li><strong>Voice &amp; Audio:</strong> Native speech-to-text input and text-to-speech playback for verses and AI responses</li>
        </ul>

        <h2>User Responsibilities</h2>
        <p>As a user of this Service, you agree to:</p>
        <ul>
            <li>Use the application for lawful and educational purposes only</li>
            <li>Respect the sacred nature of the content provided</li>
            <li>Not use the Service in any way that could damage, disable, or impair the application</li>
            <li>Not attempt to gain unauthorized access to any part of the Service</li>
        </ul>

        <h2>Open Source &amp; Intellectual Property Rights</h2>
        <p>The Bhagavad Gita text itself is a sacred scripture in the public domain. This application is an <strong>open-source project</strong> licensed under the <strong>MIT License</strong>, with source code available at <a href="https://github.com/ravikovind/gita" target="_blank">github.com/ravikovind/gita</a>.</p>

        <p>You are free to view, fork, modify, and contribute to the source code in accordance with the terms of the MIT License.</p>

        <h3>Content Attribution</h3>
        <p>The Bhagavad Gita content in this application is provided through Pt. Prashant Tripathi's Bhagavad Gita API. We are grateful for this valuable resource.</p>

        <h2>Disclaimer of Warranties</h2>
        <p>This Service is provided on an "as is" and "as available" basis. We make no warranties, expressed or implied, regarding:</p>
        <ul>
            <li>The accuracy, completeness, or reliability of the content</li>
            <li>The availability or uninterrupted access to the Service</li>
            <li>The correction of defects or errors</li>
            <li>The suitability of the Service for your particular needs</li>
        </ul>

        <h2>AI-Generated Content Disclaimer</h2>
        <p>Gita AI responses are generated locally using Retrieval-Augmented Generation (RAG) and optional on-device language models for educational and reflective purposes only.</p>
        <ul>
            <li>On-device AI models may occasionally produce inaccurate, incomplete, or paraphrased interpretations. Always verify teachings against the cited Sanskrit, Hindi, and English verses in the Application.</li>
            <li>AI responses do not constitute professional, medical, legal, or formal religious counsel.</li>
            <li>Downloading optional on-device AI models requires sufficient device storage and internet data; downloaded models are subject to their respective open-source model licenses.</li>
        </ul>

        <h2>Limitation of Liability</h2>
        <p>To the maximum extent permitted by law, the developers of Bhagavad Gita: Hindi & English shall not be liable for any indirect, incidental, special, consequential, or punitive damages, or any loss of profits or revenues, whether incurred directly or indirectly, or any loss of data, use, goodwill, or other intangible losses resulting from:</p>
        <ul>
            <li>Your use or inability to use the Service</li>
            <li>Any unauthorized access to or use of our servers</li>
            <li>Any interruption or cessation of transmission to or from the Service</li>
            <li>Any bugs, viruses, or other harmful code that may be transmitted through the Service</li>
        </ul>

        <h2>Free Service</h2>
        <p>This application is provided completely free of charge. We do not sell any products or services through this application, and there are no in-app purchases or subscription fees.</p>

        <h2>Updates and Modifications</h2>
        <p>We reserve the right to modify, suspend, or discontinue the Service at any time without prior notice. We may also update these Terms and Conditions from time to time. Continued use of the Service after such changes constitutes acceptance of the new terms.</p>

        <h2>Third-Party Services</h2>
        <p>Our Service uses Firebase Crashlytics for crash reporting and diagnostics. By using our Service, you also agree to Google's terms of service for Firebase. Please refer to our Privacy Policy for more information about how crash data is collected and used.</p>

        <h2>No Religious Affiliation</h2>
        <p>While this application provides access to the sacred text of the Bhagavad Gita, it is not affiliated with any religious organization. The content is provided for educational and spiritual purposes only.</p>

        <h2>Age Restrictions</h2>
        <p>This Service is intended for users of all ages. However, users under the age of 13 should use the Service under parental supervision.</p>

        <h2>Governing Law</h2>
        <p>These Terms and Conditions shall be governed by and construed in accordance with the laws of India, specifically the state of Karnataka, without regard to its conflict of law provisions.</p>

        <h2>Severability</h2>
        <p>If any provision of these Terms and Conditions is found to be invalid or unenforceable, the remaining provisions shall continue to be valid and enforceable to the fullest extent permitted by law.</p>

        <h2>Contact Information</h2>
        <p>If you have any questions about these Terms and Conditions, please contact us:</p>
        <ul>
            <li>By email: <a href="mailto:hey.ravikovind@gmail.com">hey.ravikovind@gmail.com</a></li>
        </ul>

        <h2>Acknowledgment</h2>
        <p>By using Bhagavad Gita: Hindi & English, you acknowledge that you have read, understood, and agree to be bound by these Terms and Conditions.</p>
    </div>
</body>
</html>
""";

class TermsConditionsPage extends StatelessWidget {
  const TermsConditionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)?.termsOfService ??
            "Terms and Conditions"),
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
