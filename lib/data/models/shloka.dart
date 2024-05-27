/*
<center><h1>Bhagavad Gita API</h1></center>
<p align="center"><img alt="Bhagavad Gita API" src="https://raw.githubusercontent.com/vedicscriptures/bhagavad-gita-api/main/docs/gita-logo.jpg" width="300vw"/></p>
<p align="center">
	<a href="https://github.com/PtPrashantTripathi"><img alt="Devloper" src="https://img.shields.io/badge/Devloper-Pt.%20Prashant%20Tripathi-Success.svg?style=flat-square"/></a>
	<a href="https://github.com/vedicscriptures/bhagavad-gita-api/LICENSE"><img alt="License" src="https://img.shields.io/github/license/vedicscriptures/bhagavad-gita-api.svg?style=flat-square"/></a>
	<a href="https://ptprashanttripathi.github.io"><img alt="Website Status" src="https://img.shields.io/website/http/ptprashanttripathi.github.io.svg?down_message=Down&up_message=Online&style=flat-square"/></a>
	<a href="https://github.com/vedicscriptures/bhagavad-gita-api/stargazers"><img alt="stars-shield" src="https://img.shields.io/github/stars/vedicscriptures/bhagavad-gita-api.svg?style=flat-square"/></a>
	<a href="https://github.com/vedicscriptures/bhagavad-gita-api/network/members"><img alt="forks-shield" src="https://img.shields.io/github/forks/vedicscriptures/bhagavad-gita-api.svg?style=flat-square"/></a>
	<a href="https://github.com/vedicscriptures/bhagavad-gita-api/graphs/traffic"><img alt="Total-Downlode" src="https://img.shields.io/github/downloads/vedicscriptures/bhagavad-gita-api/total.svg?style=flat-square"/></a>
</p>
<p align="center">
	<a href="https://ptprashanttripathi.github.io">View Demo</a> · <a href="https://github.com/PtPrashantTripathi/ptprashanttripathi.github.io/issues/new/choose">Report Bug</a> · <a href="https://github.com/PtPrashantTripathi/ptprashanttripathi.github.io/issues/new/choose">Request Feature</a>
</p>
<p align="center">
	<i>Loved the tool? Please consider <a href="https://paypal.me/ptprashanttripathi/100">donating</a> 💸 to help it improve!</i><br>
	<a href="https://paypal.me/PtPrashantTripathi"><img height='23' src="https://img.shields.io/badge/support-PayPal-blue?logo=PayPal&style=flat-square&label=Donate" alt="Donate"/></a>
	<a href='https://ko-fi.com/ptprashanttripathi' target='_blank'><img height='23' width="100" src='https://cdn.ko-fi.com/cdn/kofi3.png?v=2' alt='Buy Coffee for ptprashanttripathi' /></a>
	<a href="https://www.buymeacoffee.com/ptprashant09" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/default-orange.png" alt="Buy Me A Coffee" height="23" width="100" style="border-radius:1px" /></a>
	<a href="https://ptprashanttripathi.github.io/linkpe?pa=pt1998@ybl&pn=Pt.+Prashant+Tripati" target="_blank"><img src="https://raw.githubusercontent.com/PtPrashantTripathi/linkpe/main/img/linkpebadge.svg" alt="Support Via UPI" height="23" style="border-radius:1px" /></a>
</p>

## About

Bhagavad-Gita-API is A lightweight Node.js based Bhagavad Gita API server 

## 🚀 How to use

1. to get gita API description

- **Endpoint** `https://vedicscripturesapi.herokuapp.com/`

2. to get SVG of Random gita shlok(Verse)

- **Endpoint** `https://vedicscripturesapi.herokuapp.com/gita.svg`

- **Response**
![bhagavad-gita-api](https://vedicscripturesapi.herokuapp.com/gita.svg)

3. to get Random gita shlok(Verse)

- **Endpoint** `https://vedicscripturesapi.herokuapp.com/gita`

4. to get All Chapters details

- **Endpoint** `https://vedicscripturesapi.herokuapp.com/chapters`

5. to get Particular single Chapters details

- **Endpoint** `https://vedicscripturesapi.herokuapp.com/gita{/cp}`

*:ch - chapter number*

- **Response**
```json
{
  "chapter_number": 2,
  "verses_count": 72,
  "name": "सांख्ययोग",
  "meaning": {
    "en": "Transcendental Knowledge",
    "hi": "गीता का सार"
  },
  "summary": {
    "en": "The second chapter of the Bhagavad Gita is Sankhya Yoga. This is the most important chapter of the Bhagavad Gita as Lord Krishna condenses the teachings of the entire Gita in this chapter. This chapter is the essence of the entire Gita. \nSankhya Yoga can be categorized into 4 main topics - \n1. Arjuna completely surrenders himself to Lord Krishna and accepts his position as a disciple and Krishna as his Guru. He requests Krishna to guide him on how to dismiss his sorrow.\n2. Explanation of the main cause of all grief, which is ignorance of the true nature of Self.\n3. Karma Yoga - the discipline of selfless action without being attached to its fruits.\n4. Description of a Perfect Man - One whose mind is steady and one-pointed.",
    "hi": "भगवद गीता का दूसरा अध्याय सांख्य योग है। यह अध्याय भगवद गीता का सबसे महत्वपूर्ण अध्याय है क्योंकि इसमें भगवान श्रीकृष्ण संपूर्ण गीता की शिक्षाओं को संघनित करते हैं। यह अध्याय पूरी गीता का सार है।\nसांख्य योग को 4 मुख्य विषयों में वर्गीकृत किया जा सकता है - \n१. अर्जुन ने पूरी तरह से भगवान कृष्ण को आत्मसमर्पण किया और उन्हें अपने गुरु के रूप में स्वीकार किया।\n२. सभी दु:खों के मुख्य कारणों की व्याख्या, जो स्व की वास्तविक प्रकृति की अज्ञानता है।\n३. कर्मयोग - अपने कर्मों के फलों से जुड़े बिना नि:स्वार्थ क्रिया का अनुशासन।\n४. एक परिपूर्ण मनुष्य का विवरण - जिसका मस्तिष्क स्थिर और एक-इशारा है।"
  },
  "translation": "Sankhya Yoga",
  "transliteration": "Sānkhya Yog"
}
```

6. to get particular verse of a chapter
- **Endpoint** `https://vedicscripturesapi.herokuapp.com/gita{/cp}`

*:ch - Adhyay(chapter) number*
*:vr - shlok(verse) number*

- **Response**
```json
{
  "meta": "Bhagavad Gita Chapter 18 Verse 77",
  "metahi": "भगवद् गीता 18.77",
  "shlok": "तच्च संस्मृत्य संस्मृत्य रूपमत्यद्भुतं हरेः।विस्मयो मे महान् राजन् हृष्यामि च पुनः पुनः।।18.77।। ",
  "htsrsd": "।।18.77।।हे राजन् भगवान् श्रीकृष्णके उस अत्यन्त अद्भुत विराट्रूपको याद करकरके मेरेको बड़ा भारी आश्चर्य हो रहा है और मैं बारबार हर्षित हो रहा हूँ। ",
  "htstma": "।।18.77।। हे राजन श्री हरि के अति अद्भुत रूप को भी पुन पुन स्मरण करके मुझे महान् विस्मय होता है और मैं बारम्बार हर्षित हो रहा हूँ।। ",
  "transliteration": "Taccha samsmritya samsmritya roopamatyadbhutam hareh;\nVismayo me mahaan raajan hrishyaami cha punah punah. ",
  "englishmeaning": "tat—that; cha—and; sansmṛitya saṁsmṛitya—remembering repeatedly; rūpam—cosmic form; ati—most; adbhutam—wonderful; hareḥ—of Lord Krishna; vismayaḥ—astonishment; me—my; mahān—great; rājan—King; hṛiṣhyāmi—I am thrilled with joy; cha—and; punaḥ punaḥ—over and over again ",
  "hcsrsd": "।।18.77।। व्याख्या --   तच्च संस्मृत्य ৷৷. पुनः पुनः -- सञ्जयने पीछेके श्लोकमें भगवान् श्रीकृष्ण और अर्जुनके संवादको तोअद्भुत बताया? पर यहाँ भगवान्के विराट्रूपकोअत्यन्त अद्भुत बताते हैं। इसका तात्पर्य है कि संवादको तो अब भी पढ़ सकते हैं? उसपर विचार कर सकते हैं? पर उस विराट्रूपके दर्शन अब नहीं हो सकते। अतः वह रूप अत्यन्त अद्भुत है।ग्यारहवें अध्यायके नवें श्लोकमें सञ्जयने भगवान्को महायोगेश्वरः कहा था। यहाँ विस्मयो मे महान् पदोंसे कहते हैं कि ऐसे महायोगेश्वर भगवान्के रूपको याद करनेसे महान् विस्मय होगा ही। दूसरी बात? अर्जुनको,तो भगवान्ने कृपासे द्रवित होकर विश्वरूप दिखाया? पर मेरेको तो व्यासजीकी कृपासे देखनेको मिल गयायद्यपि भगवान्ने रामावतारमें कौसल्या अम्बाको विराट्रूप दिखाया और कृष्णावतारमें यशोदा मैयाको तथा कौरवसभामें दुर्योधन आदिको विराट्रूप दिखाया तथापि वह रूप ऐसा अद्भुत नहीं था कि जिसकी दाढ़ोंमें बड़ेबड़े योद्धालोग फँसे हुए हैं और दोनों सेनाओँका महान् संहार हो रहा है। इस प्रकारके अत्यन्त अद्भुत रूपको याद करके सञ्जय कहते हैं कि राजन् यह सब जो व्यासजी महाराजकी कृपासे ही मेरेको देखनेको मिला है। नहीं तो ऐसा रूप मेरेजैसेको कहाँ देखनेको मिलता सम्बन्ध --  गीताके आरम्भमें धृतराष्ट्रका गूढ़ाभिसन्धिरूप प्रश्न था कि युद्धका परिणआम क्या होगा अर्थात् मेरे पुत्रोंकी विजय होगी या पाण्डुपुत्रोंकी आगेके श्लोकमें सञ्जय धृतराष्ट्रके उसी प्रश्नका उत्तर देते हैं। ",
  "hcsca": "।।18.77।। भगवान् श्रीकृष्ण ने अर्जुन को अपना विश्वरूप दर्शाया था जिसका यहाँ संजय स्मरण कर रहा है। सहृदय व्यक्ति के लिए यह विश्वरूप इतना ही प्रभावकारी है? जितना कि गीता का ज्ञान एक बुद्धिमान व्यक्ति के लिए अविस्मरणीय है। वेदों में वर्णित विराट् पुरुष का दर्शन चौंका देने वाला है और गीता में? निसन्देह वह अति प्रभावशाली है। परन्तु कोई आवश्यक नहीं है कि यह महर्षि व्यास जी की केवल काव्यात्मक कल्पना ही हो दूसरे भी अनेक लोग हैं? जिनके अनुभव भी प्राय इसी के समान ही हैं।यदि गीता का तत्त्वज्ञान? मानव जीवन के गौरवशाली प्रयोजन को उद्घाटित करते हुए मनुष्य के बौद्धिक पक्ष को अनुप्राणित और हर्षित करता है? तो प्रत्येक नामरूप? अनुभव और परिस्थिति में मन्दस्मित वृन्दावनबिहारी भगवान् श्रीकृष्ण का दर्शन प्रेमरस से मदोन्मत्त भक्तों के हृदयों को जीवन प्रदायक हर्ष से आह्लादित कर देता है।मेरा ऐसा विचार है कि यदि संजय को स्वतन्त्रता दी जाती? तो उसने श्रीमद्भगवद्गीता पर एक सम्पूर्ण संजय गीता की रचना कर दी होती जब ज्ञान के मौन से बुद्धि हर्षित होती है? और प्रेम के आलिंगन में हृदय उन्मत्त होता है? तब मनुष्य अनुप्राणित कृतकृत्यता के भाव में आप्लावित हो जाता है।कृतकृत्यता के सन्तोष का वर्णन करने में भाषा एक दुर्बल माध्यम है इसलिए? अपनी मन की प्रबलतम भावना का और अधिक विस्तार किये बिना? संजय अपने दृढ़विश्वास को? गीता के इस अन्तिम एक श्लोक में? सारांशत घोषित करता है ",
  "etsga": "18.77 O king, repeatedly recollecting that greatly extraordinary form of Hari, I am struck with wonder. And I rejoice again and again. ",
  "etssa": "18.77 And, remembering again and again, also that most wonderful form of Hari, great is my wonder, O King; and I rejoice again and again. ",
  "etdss": "18.77. O great king ! On recalling in the mind that extremely wonderful supreme form of Hari, I am amazed and I feel joyous again and again. ",
  "ecssa": "18.77 तत् that? च and? संस्मृत्य having remembered? संस्मृत्य having remembered? रूपम् the form? अत्यद्भुतम् the most wonderful? हरेः of Hari? विस्मयः wonder? मे my? महान् great? राजन् O King? हृष्यामि (I) rejoice? च and? पुनः again? पुनः again.Commentary Form The Cosmic Form. (Cf.XI) ",
  "scetsga": "18.77 And, rajan, O King; samsmrtya samsmrtya, repeatedly recollecting; tat, that; ati-adbhutam, greatly extraordinary; rupam, form, the Cosmic form; hareh, of Hari; mahan vismayah me, I am struck with great wonder. And hrsyami, I rejoice; punah punah, again and again. ",
  "scetdss": "18.77 See Comment under 18.78 ",
  "scetssa": "18.77 Great amazement is caused in me, stirred by joy born of the repeated remembrance of that most marvellous and sovereign form of the Lord revealed to Arjuna and directly witnessed by me. I rejoice again and again. Why say more? ",
  "chakravarthi": "No commentary by Sri Visvanatha Cakravarti Thakur. ",
  "rudra": "\nWhen Sanjaya reflects on the immaculate and amazing, wonderous and\nastounding visvarupa or universal form He is inundated by waves of ecstasy. ",
  "brahma": "There is no commentary for this verse. ",
  "shri": "\nThe phrase rupam atyadbhutam refers to the phenomenal visvarupa or\nuniversal form exhibited by Lord Krishna on the battlefield that was\ndescribed in chapter 11 which Sanjaya had observed in astonishment by the\npower of his celestial vision. The more he remembered this amazing and\nastonishing visvarupa the more rapturous and ecstatic he became by its\ntranscendental magnificence. Marvelling in wondrous ecstasy he is\nincessantly inundated by waves of rapture. ",
  "kumar": "The phrase rupam atyadbhutam refers to the phenomenal visvarupa or\nuniversal form exhibited by Lord Krishna on the battlefield that was\ndescribed in chapter 11 which Sanjaya had observed in astonishment by the\npower of his celestial vision. The more he remembered this amazing and\nastonishing visvarupa the more rapturous and ecstatic he became by its\ntranscendental magnificence. Marvelling in wondrous ecstasy he is\nincessantly inundated by waves of rapture. "
}
```

#### Attribute Results

- **meta** : meta in English

- **metahi** : meta in Hindi

- **shlok** :  shlok 
	source : GEETA PRESS GORAKHPUR's **SHRIMAD BHAGWAT GITA** https://www.gitapress.org/

- **htsrsd** : Hindi Translation by **Swami Ramsukhdas Ji** 
	- source : http://www.swamiramsukhdasji.net

- **htstma** : Hindi Translation by **Swami Tejomayananda Saraswati Ji**
	- source : http://www.chinmayamission.com/the-holy-gita/

- **transliteration** :  shlok to English Transliteration 
	- source : **Bhagavad Gita As It Is** Original by **Shree Prabhupada Ji** https://www.asitis.com/

- **englishmeaning** :  shlok to English Translation (source : wiki) 
	- source : **Bhagavad Gita As It Is** Original by **Shree Prabhupada Ji** https://www.asitis.com/

- **hcsrsd** : Hindi Commentary by **Swami Ram Sukhdas Ji**
	- source : http://www.swamiramsukhdasji.net

- **hcsca** : Hindi Commentary by **Swami Chinmayananda Saraswati Ji**
	- source : https://chinmaya-boston.org/

- **etsga** : English Translation by **Swami Gambirananda Ji**
	- source : https://shop.advaitaashrama.org/product/bhagavad-gita-hb-by-swami-gambhirananda/

- **etssa** : English Translation by **Swami Sivananda Ji Maharaj**
	- source : https://www.dlshq.org/saints/siva.htm

- **etdss** : English Translation by **Dr. S. Sankaranarayan Ji**
	- source : https://archive.org/details/ShrimatBhagavatGitaWithGitarthaSangrahaOfAbhinavaguptaIIDr.S.SankaraNarayanan

- **ecssa** : English Commentary by **Swami Sivananda Ji Maharaj**
	- source : https://www.dlshq.org/download/bgita.htm

- **scetsga** : English Commentary (Trans.) By **Sri Shankaracharya Ji**
	- source : https://www.rarebooksocietyofindia.org/book_archive/196174216674_10152992577146675.pdf

- **scetdss** : English Commentary (Trans.) By **Dr. S. Sankaranarayan Ji**
	- source : https://archive.org/details/ShrimatBhagavatGitaWithGitarthaSangrahaOfAbhinavaguptaIIDr.S.SankaraNarayanan

- **scetssa** : English Commentary (Trans.) By **Ramanuja Ji**
	- source : http://www.srimatham.com/uploads/5/5/4/9/5549439/ramanuja_gita_bhashya.pdf

- **chakravarthi** : English Commentary By **Vishwanath Chakravarti Thakur Ji**
	- source : https://www.iskconbangalore.org/blog/sri-vishvanatha-chakravarti-thakura/

- **rudra** : English Commentary by Rudra Vaishnava Sampradaya
	- source : https://en.wikipedia.org/wiki/Rudra_Sampradaya

- **brahma** : English Commentary by Brahma Vaishnava Sampradaya
	- source : https://www.harekrsna.com/philosophy/gss/sadhu/sampradayas/brahma/brahma.htm

- **shri** : English Commentary by Shri Vaishnava Sampradaya  
	- source : http://srivaishnavam.in/

- **kumar** : English Commentary by Kumara Vaishnava Sampradaya 
	- source : https://www.harekrsna.com/philosophy/gss/sadhu/sampradayas/kumara/kumara.htm

## 💻 Built with

<img alt="Node.js" src="https://img.shields.io/badge/node.js%20-%2343853D.svg?&style=for-the-badge&logo=node.js&logoColor=white"/>
<img src="https://img.shields.io/badge/express.js%20-%23404d59.svg?&style=for-the-badge"/>
<img src ="https://img.shields.io/badge/MongoDB-%234ea94b.svg?&style=for-the-badge&logo=mongodb&logoColor=white"/>
<img src="https://img.shields.io/badge/heroku%20-%23430098.svg?&style=for-the-badge&logo=heroku&logoColor=white"/>

## 🙏 Support ✨
<table>
	<tr>
		<th align="center">
			<a href="https://github.com/ptprashanttripathi">
				<sub><b>Pt. Prashant Tripathi</b></sub>
			</a>
		</th>
  	</tr>
 	<tr>
		<td align="center">
			<a href="https://github.com/ptprashanttripathi">
				<img src="https://avatars2.githubusercontent.com/u/26687933?s=200&v=4" width="100px;" alt=""/>
			</a>
		</td>
	</tr>
</table>  

## Questions and Feedback

**Please contact me using one of the following:**

[![](https://img.shields.io/badge/twitter-%231DA1F2.svg?&style=for-the-badge&logo=twitter&logoColor=white)](https://twitter.com/ptprashant09) 
[![](https://img.shields.io/badge/linkedin-%230077B5.svg?&style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/ptprashanttripathi/) 
[![](https://img.shields.io/badge/instagram-%23E4405F.svg?&style=for-the-badge&logo=instagram&logoColor=white)](https://www.instagram.com/ptprashanttripathi/) 
[![](https://img.shields.io/badge/telegram-%233498DB.svg?&style=for-the-badge&logo=telegram&logoColor=white)](https://t.me/ptprashanttripathi/) 
[![](https://img.shields.io/badge/facebook-%231877F2.svg?&style=for-the-badge&logo=facebook&logoColor=white)](https://www.facebook.com/ptprashanttripathi) 
[![](https://img.shields.io/badge/DEV.TO-%230A0A0A.svg?&style=for-the-badge&logo=dev-dot-to&logoColor=white)](https://dev.to/ptprashanttripathi)

<hr>
<p align="center">  
Developed with ❤️ in India 🇮🇳 
</p>
*/

import 'package:equatable/equatable.dart';

/// [Shloka] is a class which contains all the details of a single shlok.
class Shloka extends Equatable {
  const Shloka({
    this.verseNumber,
    this.meta,
    this.metahi,
    this.shlok,
    this.htsrsd,
    this.htstma,
    this.transliteration,
    this.englishmeaning,
    this.hcsrsd,
    this.hcsca,
    this.etsga,
    this.etssa,
    this.etdss,
    this.ecssa,
    this.scetsga,
    this.scetdss,
    this.scetssa,
    this.chakravarthi,
    this.rudra,
    this.brahma,
    this.shri,
    this.kumar,
  });

  /// [verseNumber] is verse number of shlok
  final int? verseNumber;

  /// [shlok] is shlok in
  final String? shlok;

  /// [transliteration] is transliteration of shlok in english
  final String? transliteration;

  /// [englishmeaning] is english meaning of shlok
  final String? englishmeaning;

  /// [htsrsd] Hindi Translation by **Swami Ramsukhdas Ji**
  final String? htsrsd;

  /// [htstma] Hindi Translation by **Swami Tejomayananda Saraswati Ji**
  final String? htstma;

  /// [hcsrsd] Hindi Commentary by **Swami Ram Sukhdas Ji**
  final String? hcsrsd;

  /// [hcsca] Hindi Commentary by **Swami Chinmayananda Saraswati Ji**
  final String? hcsca;

  /// [etsga] English Translation by **Swami Gambirananda Ji**
  final String? etsga;

  /// [etssa] English Translation by **Swami Sivananda Ji Maharaj**
  final String? etssa;

  /// [etdss] English Translation by **Dr. S. Sankaranarayan Ji**
  final String? etdss;

  /// [ecssa]  English Commentary by **Swami Sivananda Ji Maharaj**
  final String? ecssa;

  /// [scetsga]  English Commentary (Trans.) By **Sri Shankaracharya Ji**
  final String? scetsga;

  /// [scetdss]  English Commentary (Trans.) By **Dr. S. Sankaranarayan Ji**
  final String? scetdss;

  /// [scetssa]  English Commentary (Trans.) By **Ramanuja Ji**
  final String? scetssa;

  /// [chakravarthi]  English Commentary By **Vishwanath Chakravarti Thakur Ji**
  final String? chakravarthi;

  /// [rudra]  English Commentary by Rudra Vaishnava Sampradaya
  final String? rudra;

  /// [brahma]  English Commentary by Brahma Vaishnava Sampradaya
  final String? brahma;

  /// [shri]  English Commentary by Shri Vaishnava Sampradaya
  final String? shri;

  /// [kumar]  English Commentary by Kumara Vaishnava Sampradaya
  final String? kumar;

  /// [meta] is meta of shlok in english
  final String? meta;

  /// [metahi] is meta of shlok in hindi
  final String? metahi;

  factory Shloka.fromJson(Map<String, dynamic> json) => Shloka(
        verseNumber: int.tryParse('${json["verse_number"]}'),
        meta: json["meta"]?.toString(),
        metahi: json["metahi"]?.toString(),
        shlok: json["shlok"]?.toString(),
        htsrsd: json["htsrsd"]?.toString(),
        htstma: json["htstma"]?.toString(),
        transliteration: json["transliteration"]?.toString(),
        englishmeaning: json["englishmeaning"]?.toString(),
        hcsrsd: json["hcsrsd"]?.toString(),
        hcsca: json["hcsca"]?.toString(),
        etsga: json["etsga"]?.toString(),
        etssa: json["etssa"]?.toString(),
        etdss: json["etdss"]?.toString(),
        ecssa: json["ecssa"]?.toString(),
        scetsga: json["scetsga"]?.toString(),
        scetdss: json["scetdss"]?.toString(),
        scetssa: json["scetssa"]?.toString(),
        chakravarthi: json["chakravarthi"]?.toString(),
        rudra: json["rudra"]?.toString(),
        brahma: json["brahma"]?.toString(),
        shri: json["shri"]?.toString(),
        kumar: json["kumar"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "verse_number": verseNumber,
        "meta": meta,
        "metahi": metahi,
        "shlok": shlok,
        "htsrsd": htsrsd,
        "htstma": htstma,
        "transliteration": transliteration,
        "englishmeaning": englishmeaning,
        "hcsrsd": hcsrsd,
        "hcsca": hcsca,
        "etsga": etsga,
        "etssa": etssa,
        "etdss": etdss,
        "ecssa": ecssa,
        "scetsga": scetsga,
        "scetdss": scetdss,
        "scetssa": scetssa,
        "chakravarthi": chakravarthi,
        "rudra": rudra,
        "brahma": brahma,
        "shri": shri,
        "kumar": kumar,
      };

  @override
  List<Object?> get props => [
        verseNumber,
        meta,
        metahi,
        shlok,
        htsrsd,
        htstma,
        transliteration,
        englishmeaning,
        hcsrsd,
        hcsca,
        etsga,
        etssa,
        etdss,
        ecssa,
        scetsga,
        scetdss,
        scetssa,
        chakravarthi,
        rudra,
        brahma,
        shri,
        kumar,
      ];
}
