// uxAudit screen model — a data mirror of the real Flutter screens in app/lib/features*.
// Each screen records the concrete metrics the UX audit needs: surface/text colors
// (for WCAG contrast), interactive tap targets (size in logical dp), and the nav graph
// (for crisis reachability). This is the thing the app "records itself" with.
//
// `rev` = iteration revision; rev 0 is the current scaffold as built, rev 1+ are the
// fixes we iterate in. The audit runs against whatever `rev` is active.

// --- colors used in the actual screens (from the Flutter widgets we wrote) ---
const COLORS = {
  teal:        '#3FA0B0',
  white:       '#FFFFFF',
  pageLight:   '#FFFFFF',
  grey:        '#9E9E9E',   // Colors.grey  (subtitle/secondary text)
  greyDark:    '#595959',   // Colors.grey[700]
  orange50:    '#FFF3E0',   // Colors.orange.shade50 (crisis banner bg)
  orange:      '#FF9800',
  red700:      '#D32F2F',
  // rev1 (fixed) accessible text colors
  textDark:    '#1F2933',   // passes AA on white and on orange50
  dangerDark:  '#7A0000',   // passes AA for danger text on orange50
};

// WCAG helpers
function relLum(hex) {
  const c = hex.replace('#','');
  const toLinear = (n)=>{ n/=255; return n<=0.03928 ? n/12.92 : Math.pow((n+0.055)/1.055,2.4); };
  const r=parseInt(c.slice(0,2),16), g=parseInt(c.slice(2,4),16), b=parseInt(c.slice(4,6),16);
  return 0.2126*toLinear(r)+0.7152*toLinear(g)+0.0722*toLinear(b);
}
function contrast(fg, bg){ const l1=relLum(fg), l2=relLum(bg); const hi=Math.max(l1,l2), lo=Math.min(l1,l2);
  return (hi+0.05)/(lo+0.05); }

// --- the app's nav graph (for crisis reachability) ---
// bottom nav reaches 'emergency' from every shell screen in 1 tap.
const NAV = {
  home:      { emergency: 1, courses: 1, account: 1, subscription: 1 },
  courses:   { emergency: 1, home: 1, course: 1 },
  course:    { courses: 1, episode: 1 },
  episode:   { home: 1 },
  panic:     { home: 1, crisis: 1 },
  crisis:    { home: 1 },
  account:   { emergency: 1, subscription: 1, profile: 1 },
  subscription:{ emergency: 1 },
};

// Build the screen model for a given revision.
function screensFor(rev, colors = COLORS) {
  const base = [
    {
      id: 'home', name: 'Home',
      // secondary text used Colors.grey (#9E9E9E) on white -> the real issue we fix
      pairs: [
        { fg: colors.teal,     bg: colors.pageLight, text: 'greeting', size: 28, role: 'heading' },
        { fg: rev === 0 ? colors.grey : colors.textDark, bg: colors.pageLight, text: 'subtitle', size: 14, role: 'body' },
      ],
      // 6 mood chips -> cognitive-load / information density finding; we trim to 4 later
      moodChips: rev === 0 ? 6 : 4,
      // emergency shortcut tap target fine (>=44). 
      controls: [{ id: 'emergencyShortcut', dp: 64, label: 'Panic or crisis? help now' }],
    },
    {
      id: 'panic', name: 'Emergency/Panic',
      pairs: [
        { fg: rev === 0 ? colors.white : colors.textDark, bg: colors.orange50, text: 'safe banner', size: 16, role: 'body' },
        { fg: rev === 0 ? colors.red700 : colors.dangerDark, bg: colors.orange50, text: 'danger banner', size: 16, role: 'body' },
      ],
      // STOP / timer pill controls are small in rev 0 (real issue)
      controls: [
        { id: 'breatheCard', dp: 88 },
        { id: 'groundCard',  dp: 88 },
        { id: 'calmAudio',   dp: rev === 0 ? 36 : 48, label: 'Calm audio' },
        { id: 'stopPill',    dp: rev === 0 ? 32 : 44, label: 'Stop', danger: true },
      ],
    },
    {
      id: 'crisis', name: 'Crisis & Emergency',
      // hotlines are 56dp list tiles -> fine
      pairs: [
        { fg: colors.greyDark, bg: colors.orange50, text: 'disclaimer', size: 14, role: 'body' },
      ],
      controls: [
        { id: 'hotlineES112', dp: 56, label: 'Emergency 112' },
        { id: 'hotline988',   dp: 56, label: '988 lifeline' },
      ],
    },
    {
      id: 'subscription', name: 'Subscription',
      pairs: [
        { fg: rev === 0 ? colors.grey : colors.textDark, bg: colors.pageLight, text: 'freeNote', size: 12, role: 'body' },
      ],
      controls: [{ id: 'subscribeBtn', dp: 44 }, { id: 'restore', dp: rev === 0 ? 32 : 44 }],
    },
    {
      id: 'course', name: 'Course / Episode list',
      // rev0: the Emergency affordance on non-shell screens relies on the bottom tab
      // icon with NO label and no crisis color -> discoverability finding in rev 0
      crisisAffordance: rev === 0
        ? { labeled: false, crisisColor: false, label: '' }
        : { labeled: true, crisisColor: true, label: 'Emergency' },
      pairs: [{ fg: colors.greyDark, bg: colors.pageLight, text: 'episode title', size: 16, role: 'body' }],
      controls: [{ id: 'episodeRow', dp: 56 }],
    },
  ];
  return base;
}

module.exports = { screensFor, contrast, relLum, NAV, COLORS };
