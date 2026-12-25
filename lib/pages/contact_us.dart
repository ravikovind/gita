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
        .contact-card {
            background-color: #fff8f5;
            padding: 25px;
            border-radius: 8px;
            margin-bottom: 20px;
            border-left: 4px solid #8f4e00;
        }
        .contact-card h3 {
            margin-top: 0;
            color: #8f4e00;
        }
        .icon {
            display: inline-block;
            width: 20px;
            text-align: center;
            margin-right: 10px;
        }
        .footer {
            text-align: center;
            margin-top: 40px;
            padding-top: 20px;
            border-top: 2px solid #8f4e00;
            color: #81552d;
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

        <p>We'd love to hear from you! Whether you have questions, feedback, suggestions, or need support, feel free to reach out to us through any of the channels below.</p>

        <div class="contact-card">
            <h3>📧 General Inquiries</h3>
            <p>For general questions about the Bhagavad Gita app, features, or anything else:</p>
            <p><strong>Email:</strong> <a href="mailto:hey.ravikovind@gmail.com">hey.ravikovind@gmail.com</a></p>
            <p><strong>Subject:</strong> Bhagavad Gita App - General Inquiry</p>
        </div>

        <div class="contact-card">
            <h3>🐛 Report a Problem</h3>
            <p>Found a bug or experiencing technical issues? Let us know:</p>
            <p><strong>Email:</strong> <a href="mailto:hey.ravikovind@gmail.com?subject=Problem%20Report:%20Bhagavad%20Gita%20Application&body=Please%20describe%20your%20problem%20here">hey.ravikovind@gmail.com</a></p>
            <p><strong>Subject:</strong> Problem Report: Bhagavad Gita Application</p>
            <p><strong>Please Include:</strong></p>
            <ul>
                <li>Device model and operating system</li>
                <li>App version</li>
                <li>Detailed description of the issue</li>
                <li>Steps to reproduce the problem (if applicable)</li>
                <li>Screenshots (if helpful)</li>
            </ul>
        </div>

        <div class="contact-card">
            <h3>💡 Suggestions & Feedback</h3>
            <p>Have ideas to improve the app? We're all ears!</p>
            <p><strong>Email:</strong> <a href="mailto:hey.ravikovind@gmail.com?subject=Feedback%20and%20Suggestions&body=I%20have%20some%20suggestions%20for%20the%20app">hey.ravikovind@gmail.com</a></p>
            <p><strong>Subject:</strong> Feedback and Suggestions</p>
        </div>

        <div class="contact-card">
            <h3>🤝 Contribute to the Project</h3>
            <p>Want to contribute to making this app better? We welcome:</p>
            <ul>
                <li>Translation improvements</li>
                <li>Content corrections or additions</li>
                <li>Code contributions</li>
                <li>Design suggestions</li>
                <li>Documentation help</li>
            </ul>
            <p><strong>Email:</strong> <a href="mailto:hey.ravikovind@gmail.com?subject=Contribute%20to%20Bhagavad%20Gita%20App&body=I%20want%20to%20contribute%20to%20this%20project">hey.ravikovind@gmail.com</a></p>
            <p><strong>Subject:</strong> Contribute to Bhagavad Gita App</p>
        </div>

        <div class="contact-card">
            <h3>🌟 Business & Partnerships</h3>
            <p>For business inquiries, partnerships, or collaboration opportunities:</p>
            <p><strong>Email:</strong> <a href="mailto:hey.ravikovind@gmail.com?subject=Business%20Inquiry&body=Business%20proposal%20details">hey.ravikovind@gmail.com</a></p>
            <p><strong>Subject:</strong> Business Inquiry</p>
        </div>

        <h2>Connect with the Developers</h2>

        <div class="contact-card">
            <h3>Ravi Kovind</h3>
            <p><strong>Lead Developer</strong></p>
            <p>🌐 Website: <a href="https://ravikovind.github.io" target="_blank">ravikovind.github.io</a></p>
            <p>📧 Email: <a href="mailto:hey.ravikovind@gmail.com">hey.ravikovind@gmail.com</a></p>
        </div>

        <div class="contact-card">
            <h3>Pt. Prashant Tripathi</h3>
            <p><strong>API & Data Provider</strong></p>
            <p>🌐 GitHub: <a href="https://github.com/ptprashanttripathi" target="_blank">github.com/ptprashanttripathi</a></p>
        </div>

        <h2>Response Time</h2>
        <p>We strive to respond to all inquiries within <strong>24-48 hours</strong> during business days. For urgent technical issues, please mark your email as "Urgent" in the subject line.</p>

        <h2>Before You Contact Us</h2>
        <p>Please check if your question is already answered in our:</p>
        <ul>
            <li><strong>Privacy Policy:</strong> Information about data collection and privacy</li>
            <li><strong>Terms and Conditions:</strong> Usage guidelines and legal information</li>
            <li><strong>About Page:</strong> Information about the app and team</li>
        </ul>

        <h2>Social Media & Updates</h2>
        <p>Stay updated with the latest news, features, and updates:</p>
        <p><strong>Play Store:</strong> <a href="https://play.google.com/store/apps/details?id=com.gita" target="_blank">Rate and review our app</a></p>
        <p><strong>Website:</strong> <a href="https://shrimadbhagavadgita.web.app" target="_blank">shrimadbhagavadgita.web.app</a></p>
        <p><strong>Open Source (GitHub):</strong> <a href="https://github.com/ravikovind/gita" target="_blank">github.com/ravikovind/gita</a> (MIT License)</p>

        <h2>Location</h2>
        <p><strong>Based in:</strong> Karnataka, India 🇮🇳</p>

        <h2>Frequently Asked Questions</h2>

        <h3>What is Gita AI and how does it work?</h3>
        <p>Gita AI combines local Retrieval-Augmented Generation (RAG) across all 18 chapters and verses of the Bhagavad Gita with optional on-device language models to answer your questions with relevant verse citations.</p>

        <h3>Does Gita AI work offline and is my chat private?</h3>
        <p>Yes. Once an on-device AI model is downloaded, verse retrieval, AI generation, and your conversation history all run and stay locally on your device. Your questions are never sent to our servers.</p>

        <h3>Why do I need to download an AI model?</h3>
        <p>Because Gita AI runs directly on your device without cloud AI APIs, a local model file is needed for full generative answers. Smaller models load faster and use less memory, while larger models provide richer responses. On the Web version, Gita AI uses fast local verse search.</p>

        <h3>Why might an AI answer differ slightly from a verse?</h3>
        <p>On-device language models summarize retrieved verses and may occasionally paraphrase or make mistakes. Always tap the cited chapter and verse references to read the original Sanskrit, Hindi, and English text.</p>

        <h3>How do Voice Input and Read Aloud work?</h3>
        <p>Both use your device or browser's native speech recognition and text-to-speech engines. Microphone permission is only requested when you tap the mic button, and audio is never recorded or uploaded by us.</p>

        <p>Still have questions? Email us directly at <a href="mailto:hey.ravikovind@gmail.com">hey.ravikovind@gmail.com</a>.</p>

        <div class="footer">
            <p><strong>Thank you for using Bhagavad Gita: Hindi & English!</strong></p>
            <p>We appreciate your support and feedback.</p>
            <p>Crafted with ❤️ in India 🇮🇳</p>
        </div>
    </div>
</body>
</html>
""";

class ContactUsPage extends StatelessWidget {
  const ContactUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)?.contactUs ?? "Contact Us"),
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
