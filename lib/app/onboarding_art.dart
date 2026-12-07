// Illustrations of the 4 onboarding pages (same drawings as the mockups,
// flutter_svg-friendly: arcs as paths, no dash arrays or pathLength).
// ignore_for_file: lines_longer_than_80_chars
library;

import 'format.dart';

abstract final class OnboardingArt {
  /// Phone of page 2, showing an everyday amount in the user's currency.
  static String quickAdd() => _quickAdd.replaceFirst('>3 000<', '>${_xml(fmt(Money.pivot(3)))}<').replaceFirst('>FCFA<', '>${_xml(AppFormat.currency.symbol)}<');

  static String _xml(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;');

  static const overview = r'''<svg xmlns="http://www.w3.org/2000/svg" width="350" height="360" viewBox="0 0 350 360">
<circle cx="175" cy="190" r="150" fill="#E3F1EE"></circle>
<path d="M120 44v16M112 52h16M318 132v12M312 138h12" stroke="#7FD1C7" stroke-width="3" stroke-linecap="round"></path>
<circle cx="250" cy="96" r="46" fill="none" stroke="#1B3358" stroke-opacity="0.12" stroke-width="14"></circle>
<path d="M250.0 50.0A46.0 46.0 0 1 1 204.00 95.95" fill="none" stroke="#1F7A8C" stroke-width="14" stroke-linecap="round"></path>
<circle cx="204" cy="96" r="10" fill="#FFFFFF" stroke="#1B3358" stroke-width="4"></circle>
<g transform="rotate(-10 170 160)"><rect x="92" y="118" width="150" height="74" rx="10" fill="#7FD1C7"></rect><circle cx="167" cy="152" r="16" fill="none" stroke="#1F7A8C" stroke-width="3"></circle></g>
<g transform="rotate(-3 175 165)"><rect x="100" y="128" width="150" height="74" rx="10" fill="#FFFFFF" stroke="#BFE0D9" stroke-width="2"></rect><circle cx="175" cy="160" r="16" fill="#E3F1EE"></circle><text x="175" y="165" text-anchor="middle" font-size="13" font-weight="800" fill="#1F7A8C" font-family="PlusJakartaSans">F</text><rect x="112" y="140" width="26" height="6" rx="3" fill="#DCE8F0"></rect><rect x="212" y="182" width="26" height="6" rx="3" fill="#DCE8F0"></rect></g>
<rect x="68" y="170" width="200" height="132" rx="26" fill="#1B3358"></rect>
<path d="M90 196h150" stroke="#2A4A7A" stroke-width="3" stroke-linecap="round"></path>
<rect x="206" y="216" width="78" height="50" rx="16" fill="#2A4A7A"></rect>
<circle cx="234" cy="241" r="9" fill="#7FD1C7"></circle>
<rect x="36" y="302" width="60" height="16" rx="8" fill="#E8A33D" stroke="#C9821F" stroke-width="2"></rect>
<rect x="40" y="288" width="60" height="16" rx="8" fill="#E8A33D" stroke="#C9821F" stroke-width="2"></rect>
<rect x="34" y="274" width="60" height="16" rx="8" fill="#E8A33D" stroke="#C9821F" stroke-width="2"></rect>
<circle cx="298" cy="300" r="22" fill="#E8A33D" stroke="#C9821F" stroke-width="2"></circle>
<circle cx="298" cy="300" r="13" fill="none" stroke="#FFF1DC" stroke-width="2.5"></circle>
<rect x="30" y="78" width="70" height="36" rx="18" fill="#FFFFFF"></rect>
<circle cx="49" cy="96" r="12" fill="#DDF2EC"></circle>
<path d="M44 101l10-10M46 91h8v8" fill="none" stroke="#0F7B5F" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"></path>
<rect x="66" y="92" width="22" height="8" rx="4" fill="#DDF2EC"></rect>
<rect x="262" y="160" width="70" height="36" rx="18" fill="#FFFFFF"></rect>
<circle cx="281" cy="178" r="12" fill="#FCE5DE"></circle>
<path d="M286 173l-10 10M284 183h-8v-8" fill="none" stroke="#B42318" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"></path>
<rect x="298" y="174" width="22" height="8" rx="4" fill="#FCE5DE"></rect>
</svg>''';

  static const _quickAdd = r'''<svg xmlns="http://www.w3.org/2000/svg" width="350" height="300" viewBox="0 0 350 300">
<circle cx="175" cy="160" r="135" fill="#E3F1EE"></circle>
<rect x="112" y="28" width="126" height="252" rx="26" fill="#1B3358"></rect>
<rect x="120" y="40" width="110" height="228" rx="19" fill="#FFFFFF"></rect>
<rect x="155" y="47" width="40" height="6" rx="3" fill="#DCE8F0"></rect>
<rect x="132" y="66" width="42" height="16" rx="8" fill="#FCE5DE"></rect>
<rect x="178" y="66" width="40" height="16" rx="8" fill="#F3F5F9"></rect>
<text x="175" y="122" text-anchor="middle" font-size="26" font-weight="800" fill="#0F1B2D" font-family="PlusJakartaSans">3 000</text>
<text x="175" y="140" text-anchor="middle" font-size="11" font-weight="700" fill="#5B6B80" font-family="PlusJakartaSans">FCFA</text>
<rect x="134" y="158" width="22" height="22" rx="7" fill="#E4EAF5" stroke="#1B3358" stroke-width="2"></rect>
<rect x="164" y="158" width="22" height="22" rx="7" fill="#E3F1EE"></rect>
<rect x="194" y="158" width="22" height="22" rx="7" fill="#EEE7F7"></rect>
<circle cx="175" cy="228" r="44" fill="none" stroke="#1F7A8C" stroke-opacity="0.18" stroke-width="2"></circle>
<circle cx="175" cy="228" r="32" fill="none" stroke="#1F7A8C" stroke-opacity="0.35" stroke-width="2"></circle>
<rect x="153" y="206" width="44" height="44" rx="14" fill="#1F7A8C"></rect>
<path d="M175 218v20M165 228h20" stroke="#FFFFFF" stroke-width="3.5" stroke-linecap="round"></path>
<circle cx="62" cy="100" r="30" fill="#1B3358" fill-opacity="0.06"></circle><circle cx="62" cy="96" r="30" fill="#FFFFFF"></circle>
<path d="M5 11l2-5h10l2 5M3 11h18v6H3zM7 17v2M17 17v2" transform="translate(46.4 80.4) scale(1.3)" fill="none" stroke="#1B3358" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"></path>
<circle cx="292" cy="74" r="30" fill="#1B3358" fill-opacity="0.06"></circle><circle cx="292" cy="70" r="30" fill="#FFFFFF"></circle>
<path d="M2 3h3l2.5 12h11L21 7H6M9 20.5a.5.5 0 1 0 0-1 .5.5 0 0 0 0 1zM18 20.5a.5.5 0 1 0 0-1 .5.5 0 0 0 0 1z" transform="translate(276.4 54.4) scale(1.3)" fill="none" stroke="#1F7A8C" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"></path>
<circle cx="292" cy="252" r="30" fill="#1B3358" fill-opacity="0.06"></circle><circle cx="292" cy="248" r="30" fill="#FFFFFF"></circle>
<path d="M5 12.5a10 10 0 0 1 14 0M8.5 16a5 5 0 0 1 7 0M2 9a14 14 0 0 1 20 0M12 19.5h.01" transform="translate(276.4 232.4) scale(1.3)" fill="none" stroke="#5B3D8F" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"></path>
<circle cx="250" cy="214" r="13" fill="#1B3358"></circle><text x="250" y="219" text-anchor="middle" font-size="14" font-weight="800" fill="#FFFFFF" font-family="PlusJakartaSans">1</text>
<circle cx="250" cy="104" r="13" fill="#1B3358"></circle><text x="250" y="109" text-anchor="middle" font-size="14" font-weight="800" fill="#FFFFFF" font-family="PlusJakartaSans">2</text>
<circle cx="98" cy="170" r="13" fill="#1B3358"></circle><text x="98" y="175" text-anchor="middle" font-size="14" font-weight="800" fill="#FFFFFF" font-family="PlusJakartaSans">3</text>
</svg>''';

  static const limits = r'''<svg xmlns="http://www.w3.org/2000/svg" width="350" height="330" viewBox="0 0 350 330">
<circle cx="175" cy="185" r="140" fill="#E3F1EE"></circle>
<path d="M65 240A110 110 0 0 1 285 240" fill="none" stroke="#FFFFFF" stroke-width="36" stroke-linecap="round"></path>
<path d="M65 240A110 110 0 0 1 239.66 151.01" fill="none" stroke="#2A9D8F" stroke-width="24"></path>
<path d="M239.66 151.01A110 110 0 0 1 279.62 206.01" fill="none" stroke="#E8A33D" stroke-width="24"></path>
<path d="M279.62 206.01A110 110 0 0 1 285 240" fill="none" stroke="#D64532" stroke-width="24"></path>
<text x="262" y="118" text-anchor="middle" font-size="13" font-weight="800" fill="#8A4B08" font-family="PlusJakartaSans">70 %</text>
<text x="314" y="190" text-anchor="middle" font-size="13" font-weight="800" fill="#8A3B08" font-family="PlusJakartaSans">90 %</text>
<text x="285" y="276" text-anchor="middle" font-size="13" font-weight="800" fill="#B42318" font-family="PlusJakartaSans">100 %</text>
<text x="65" y="276" text-anchor="middle" font-size="13" font-weight="700" fill="#5B6B80" font-family="PlusJakartaSans">0</text>
<line x1="175" y1="240" x2="253" y2="200" stroke="#1B3358" stroke-width="7" stroke-linecap="round"></line>
<circle cx="175" cy="240" r="16" fill="#1B3358"></circle>
<circle cx="175" cy="240" r="6" fill="#FFFFFF"></circle>
<path d="M34 72q-8 22 0 44M130 72q8 22 0 44" fill="none" stroke="#E8A33D" stroke-width="3" stroke-linecap="round"></path>
<circle cx="82" cy="98" r="38" fill="#1B3358" fill-opacity="0.06"></circle><circle cx="82" cy="94" r="38" fill="#FFFFFF"></circle>
<path d="M6 8a6 6 0 1 1 12 0c0 7 3 9 3 9H3s3-2 3-9M10 21a2 2 0 0 0 4 0" transform="translate(60.4 72.4) scale(1.8)" fill="#FFE2B8" stroke="#9A4A06" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"></path>
<circle cx="106" cy="70" r="9" fill="#D64532" stroke="#FFFFFF" stroke-width="3"></circle>
</svg>''';

  static const savings = r'''<svg xmlns="http://www.w3.org/2000/svg" width="350" height="340" viewBox="0 0 350 340">

<circle cx="175" cy="195" r="140" fill="#E3F1EE"></circle>
<path d="M150 36v14M200 36v14" stroke="#E8A33D" stroke-opacity="0.6" stroke-width="3" stroke-linecap="round"></path>
<circle cx="175" cy="62" r="17" fill="#E8A33D" stroke="#C9821F" stroke-width="2"></circle>
<circle cx="175" cy="62" r="10" fill="none" stroke="#FFF1DC" stroke-width="2.5"></circle>
<rect x="106" y="122" width="138" height="176" rx="32" fill="#FFFFFF" stroke="#1B3358" stroke-width="4"></rect>
<rect x="110" y="210" width="130" height="84" rx="28" fill="#FFF1DC"></rect>
<circle cx="140" cy="270" r="13" fill="#E8A33D" stroke="#C9821F" stroke-width="2"></circle><circle cx="140" cy="270" r="7.5" fill="none" stroke="#FFF1DC" stroke-width="2"></circle><circle cx="170" cy="276" r="13" fill="#E8A33D" stroke="#C9821F" stroke-width="2"></circle><circle cx="170" cy="276" r="7.5" fill="none" stroke="#FFF1DC" stroke-width="2"></circle><circle cx="202" cy="268" r="13" fill="#E8A33D" stroke="#C9821F" stroke-width="2"></circle><circle cx="202" cy="268" r="7.5" fill="none" stroke="#FFF1DC" stroke-width="2"></circle>
<circle cx="128" cy="248" r="13" fill="#E8A33D" stroke="#C9821F" stroke-width="2"></circle><circle cx="128" cy="248" r="7.5" fill="none" stroke="#FFF1DC" stroke-width="2"></circle><circle cx="158" cy="246" r="13" fill="#E8A33D" stroke="#C9821F" stroke-width="2"></circle><circle cx="158" cy="246" r="7.5" fill="none" stroke="#FFF1DC" stroke-width="2"></circle><circle cx="190" cy="248" r="13" fill="#E8A33D" stroke="#C9821F" stroke-width="2"></circle><circle cx="190" cy="248" r="7.5" fill="none" stroke="#FFF1DC" stroke-width="2"></circle><circle cx="220" cy="244" r="13" fill="#E8A33D" stroke="#C9821F" stroke-width="2"></circle><circle cx="220" cy="244" r="7.5" fill="none" stroke="#FFF1DC" stroke-width="2"></circle>
<circle cx="174" cy="224" r="13" fill="#E8A33D" stroke="#C9821F" stroke-width="2"></circle><circle cx="174" cy="224" r="7.5" fill="none" stroke="#FFF1DC" stroke-width="2"></circle>
<path d="M124 150v40" stroke="#E3F1EE" stroke-width="6" stroke-linecap="round"></path>
<rect x="140" y="152" width="70" height="26" rx="13" fill="#E3F1EE"></rect>
<text x="175" y="170" text-anchor="middle" font-size="13" font-weight="800" fill="#1F7A8C" font-family="PlusJakartaSans">60 %</text>
<rect x="118" y="98" width="114" height="26" rx="9" fill="#1B3358"></rect>
<rect x="155" y="107" width="40" height="7" rx="3.5" fill="#7FD1C7"></rect>
<circle cx="62" cy="150" r="36" fill="none" stroke="#FFFFFF" stroke-width="5"></circle><path d="M62.0 114.0A36.0 36.0 0 1 1 40.86 179.14" fill="none" stroke="#1F7A8C" stroke-width="5" stroke-linecap="round"></path>
<circle cx="62" cy="154" r="30" fill="#1B3358" fill-opacity="0.06"></circle><circle cx="62" cy="150" r="30" fill="#FFFFFF"></circle>
<path d="M3 10.5 12 3l9 7.5V21h-6v-6H9v6H3z" transform="translate(46.4 134.4) scale(1.3)" fill="none" stroke="#1F7A8C" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"></path>
<circle cx="290" cy="140" r="36" fill="none" stroke="#FFFFFF" stroke-width="5"></circle><path d="M290.0 104.0A36.0 36.0 0 0 1 319.11 161.18" fill="none" stroke="#9A4A06" stroke-width="5" stroke-linecap="round"></path>
<circle cx="290" cy="144" r="30" fill="#1B3358" fill-opacity="0.06"></circle><circle cx="290" cy="140" r="30" fill="#FFFFFF"></circle>
<path d="M2 9l10-5 10 5-10 5zM6 11v5c0 1.5 2.7 3 6 3s6-1.5 6-3v-5" transform="translate(274.4 124.4) scale(1.3)" fill="none" stroke="#9A4A06" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"></path>
<circle cx="60" cy="270" r="36" fill="none" stroke="#FFFFFF" stroke-width="5"></circle><path d="M60.0 234.0A36.0 36.0 0 1 1 25.77 258.84" fill="none" stroke="#1B3358" stroke-width="5" stroke-linecap="round"></path>
<circle cx="60" cy="274" r="30" fill="#1B3358" fill-opacity="0.06"></circle><circle cx="60" cy="270" r="30" fill="#FFFFFF"></circle>
<path d="M12 3 4 6v6c0 5 3.4 8.3 8 9 4.6-.7 8-4 8-9V6z" transform="translate(44.4 254.4) scale(1.3)" fill="none" stroke="#1B3358" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"></path>
<circle cx="292" cy="262" r="36" fill="none" stroke="#FFFFFF" stroke-width="5"></circle><path d="M292.0 226.0A36.0 36.0 0 0 1 326.23 250.84" fill="none" stroke="#2E4D80" stroke-width="5" stroke-linecap="round"></path>
<circle cx="292" cy="266" r="30" fill="#1B3358" fill-opacity="0.06"></circle><circle cx="292" cy="262" r="30" fill="#FFFFFF"></circle>
<path d="M5 11l2-5h10l2 5M3 11h18v6H3zM7 17v2M17 17v2" transform="translate(276.4 246.4) scale(1.3)" fill="none" stroke="#2E4D80" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"></path>
</svg>''';

}
