# Why Are We Here? Roadmap

One ayat a day, in revelation order, no ayat skipped, 6,236 ayat over about
17 years. Facebook post stays small. App and web carry the full detail in
7 steps, 5 tafsirs with citations, lessons listed.

Rules for every step: Flutter and Appwrite only, app first, web on Dokploy,
admin web only, main is production, each step on a feature branch, pull
request to main, merge only after analyze and web build pass, commit and
push after every step. UI rich and easy, a class 5 student understands
every screen, world class quality, never messy, never cheap. Every
religious claim cited, nothing invented, gentle tone, no depiction of
Allah or any prophet, no business details.

## Done

- [x] Core Flutter app and web, seed 51:56 and 52:35, 7 step detail
- [x] Archive, search, topic filters, progress, bookmarks, streak, notes
- [x] Explore, beginner path, journeys, glossary, questions, ask form
- [x] Web only admin, 7 step editor, caption generator, scheduling queue
- [x] Dokploy Dockerfile and nginx

## Next

- [x] Dokploy live on dawah.mhr.bd, image from GitHub Actions, one build at a time
- [x] Appwrite database, 8 collections, bucket and platforms provisioned
- [ ] Appwrite admin user and seed rows, admin password is set by Mahmudul
- [x] Deep UI audit, home, archive, explore, about, ayat detail, onboarding,
      settings, admin, galaxy, ayat card and mistake report in plain words
- [x] Feeling finder, anxious, lonely, grateful, searching
- [x] Galaxy progress, 6,236 stars lighting up
- [x] Misconceptions library with citations
- [x] Names of Allah journey, 13 names cited including Quran 59:22-23, dua collection, hadith of the day
- [x] Quiz and reflection, gratitude journal, reading together
- [x] Audio recitation, transliteration, word by word, root explorer
- [x] Revelation timeline and map, surah introductions
- [x] New Muslim starter guide, shahada, prayer, mosque etiquette
- [x] Translations structure, Bangla, Urdu, Hindi, Spanish picker, content research pending
- [x] Widget, notifications, offline packs, PWA, deep links structure, native widget and push pending
- [x] Courses, live classes, certificates, teacher dashboard, first lessons cited Quran 51:56 and 52:35, no class date promised until real
- [x] Street dawah kit, pamphlet and poster text cited Quran 51:56, 52:35, 2:256, place codes only, no personal tracking
- [x] Social calendar, reel script shape, podcast and newsletter outlines cited, source shown always
- [x] Accessibility, big text, dark mode, audio recitation and screen reader labels work now, sign language and braille honestly not ready yet, choice saved
- [x] Admin research checklist, scholar review, analytics, backup structure, web admin only

Work continues step by step until this list is done, then new features
are thought of, added here, and built the same way.

## Night queue, added 27 Dec 2026

- [x] Check every Explore guide for a cited source, remove or label any
      claim with no source, never invent religious content
- [x] Empty states on admin ops panel
- [x] Keyboard and screen reader labels on cards, footer links and top
      and bottom navigation, with plain tooltips, focus order check on
      live web still to confirm by hand
- [x] Small phone width pass on feeling and ayat cards, no cut off text
- [x] Offline reading check, saved ayat load back from device cache,
      covered by a test
- [x] Search with no result gives a kind, clear next step

- [x] README and admin gate match the live Dokploy site, no old Appwrite
      Sites words left
- [x] Web server sends gzip and safe headers, app code still never cached
- [x] Web page shows kind loading words, and clear help if JavaScript is off
- [ ] Dokploy redeploy after each night batch, then check dawah.mhr.bd
      still shows 1 published ayat
- [x] Large text pass on home and ayat detail, no cut off words at the
      biggest reading size, system large text respected, covered by a
      widget test at double text size on a small phone
- [x] Every change is checked by flutter analyze and flutter test in
      GitHub Actions, stale runs cancelled
- [x] Large text pass on home, ayat, explore, archive and about
      screens, no cut off words at double text size on a small phone,
      covered by widget tests, Check code green 27 Dec 2026 night
- [x] Large text pass on admin gate, scrolls at double text size,
      covered by a widget test, editor screen still to check by hand
- [x] Keyboard focus ring is clear on every button, light and dark,
      covered by a test
- [ ] Keyboard focus checked by hand on live web after Dokploy redeploy
- [x] Plain punctuation and plainer words, no em dash in app or seed text,
      hard words changed to words a class 5 reader knows
- [x] Every form asks for the right keyboard, email and password autofill
      where it helps, done and next keys in the right places
- [x] Admin editor at biggest text size, rows wrap, covered by a widget
      test, Check code green 27 Dec 2026 night
- [x] Plain punctuation guarded by a test, long dash cannot creep back
      into app, seed or docs text
- [x] Robots and sitemap, share image when the site link is posted
- [x] Web server gzips sitemap and plain text files too
