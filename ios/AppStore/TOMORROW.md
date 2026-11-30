# Guessy-Go-Round → App Store: your checklist

Everything that can be done without your Apple account is ready. Work through this top to bottom.

---

## 0. Before you start (5 min)

- [ ] Check that these pages load (they're already published):
      - https://guessy-go-round.netlify.app/privacy.html
      - https://guessy-go-round.netlify.app/support.html

## 1. Apple Developer Program ($99/year)

- [ ] https://developer.apple.com/programs/enroll → sign in with your Apple ID → enroll as **Individual**.
- [ ] Wait for the approval email (often same day, up to 48 h). You can't do steps 3–7 until it arrives.

## 2. While you wait

- [ ] Apply for the **App Store Small Business Program** (15% commission instead of 30%):
      https://developer.apple.com/app-store/small-business-program/
      You can only apply once the membership is active. Do it as soon as it is.

## 3. Agreements, tax, banking (App Store Connect → Business)

- [ ] Accept the **Paid Apps Agreement**. It's required to charge $0.99 later, so do it now.
- [ ] Add a bank account and fill in the tax forms (W-8BEN if you're not a US taxpayer, W-9 if you are).
- [ ] **EU trader status (Digital Services Act):** a paid app means you're a "trader", and Apple shows your
      address, phone and email on the App Store page in the EU. Options:
      a) declare as a trader and use an address you're fine making public, or
      b) take the EU countries out of Availability (step 5) and declare as a non-trader.

## 4. Sign and upload the build (Xcode)

1. Open `ios/GuessyGoRound.xcodeproj` in Xcode.
2. Click the **GuessyGoRound** project → target **GuessyGoRound** → **Signing & Capabilities**.
   Check "Automatically manage signing" and pick your **Team**.
   If Xcode says the bundle ID `com.edmundo.guessygoround` is taken, change it to something unique and use that in step 5.
3. Optional but recommended: plug in your iPhone, select it at the top and press ▶ to try it on a real device.
4. At the top, choose **Any iOS Device (arm64)** → menu **Product → Archive**.
5. When the Organizer opens: **Distribute App → App Store Connect → Distribute**.
   The build shows up in App Store Connect after 5–30 minutes of processing.

> Every new upload needs a higher build number: target → General → Build (1 → 2 → 3…).
> When the game (`index.html`) changes and you want it in the app, bump the build and repeat step 4.
> The website updates on its own as before.

## 5. Create the app (App Store Connect → Apps → +  → New App)

| Field | Value |
|---|---|
| Platform | iOS |
| Name | Guessy-Go-Round  *(if taken: "Guessy-Go-Round: Party Game")* |
| Primary language | English (U.S.) |
| Bundle ID | com.edmundo.guessygoround |
| SKU | GUESSYGOROUND1 |
| User access | Full access |

## 6. Fill in the listing

### App Information
| Field | Value |
|---|---|
| Subtitle (30) | Pass-the-phone party game |
| Category | Primary: **Games → Word**, Secondary: **Games → Family** |
| Content rights | "No, it does not contain, show, or access third-party content" |

### Age rating questionnaire
Answer honestly; this should come out at about **13+**:
- Mature or Suggestive Themes: **Infrequent / Mild** ("couples do in the bedroom…", "reasons people cheat")
- Sexual Content or Nudity: **None**. The jokes about it are covered by "suggestive themes" above.
- Alcohol, Tobacco, or Drug Use or References: **Infrequent / Mild** ("got drunk underage", "beer")
- Profanity or Crude Humor: **None**
- Everything else (violence, horror, gambling, contests, medical, user-generated content, web access, chat): **None / No**
- Parental controls / age assurance: No

### App Privacy (App Store Connect → App Privacy)
- Privacy Policy URL: `https://guessy-go-round.netlify.app/privacy.html`
- "Do you or your third-party partners collect data?" → **Yes**
- **Usage Data → Product Interaction**: used for **Analytics**. Linked to the user: **No**. Tracking: **No**.
- **Location → Coarse Location**: used for **Analytics**. Linked: **No**. Tracking: **No**.
  *(It's only the phone's region code, e.g. "DE", but declaring it is the safe choice.)*

### Pricing and Availability
- Price: **Free (USD 0.00)** for launch.
- After launch, open **Price Schedule → Add Pricing Change** → **USD 0.99**, starting on the date you choose.
  Friends who downloaded it while it was free keep it forever, updates included.
- Availability: all countries (or without the EU, see step 3).

### Version 1.0 page
**Screenshots** (iPhone 6.9" display): drag in the 5 files from `ios/AppStore/screenshots-captioned/` in order.
The raw versions without captions are in `ios/AppStore/screenshots/` if you prefer those.

**Promotional text (170):**
> One phone, two teams, a secret timer. Describe the word, pass the phone, beat the clock! Now with Popular Opinion: guess what most people said.

**Description:**
> Guessy-Go-Round is the party game where the phone is the hot potato.
>
> Sit in a circle, alternating teams. The player holding the phone describes the word on screen without saying it. As soon as their team guesses, pass the phone to the next player. But watch out: a secret timer is ticking, and it can go off at any moment!
>
> FEATURES
> • Over 2,400 words and phrases in 12 categories, from Food & Drinks and Geography to Pop Culture and Sayings
> • Frenzy Mode: wild rule cards change every round, like Sounds Only, Gestures Only, Forbidden Letter, Speed Round and Double Points
> • Popular Opinion: a second game where teams guess the most popular answers to survey questions, with a fast-paced Fast Round
> • English and German word lists
> • No sign-up, no ads, works offline
> • Built for parties, family game nights, road trips and dinner with friends
>
> All you need is one iPhone and a group of friends. Odd number of players? One person plays as the Joker and guesses for both teams.

**Keywords (100):**
> party game,word game,guess,charades,team,family,game night,friends,group,pass the phone,survey,quiz

**Support URL:** `https://guessy-go-round.netlify.app/support.html`
**Marketing URL (optional):** `https://guessy-go-round.netlify.app/`
**Copyright:** `2026 Edmundo` *(the name you enrolled with)*

**Build:** click "Add Build" and pick the one you uploaded in step 4.
**Encryption question:** already answered inside the app (no encryption), so you won't be asked.

**App Review Information**
- Sign-in required: **No**
- Contact: your name, phone, email (only Apple sees these)
- Notes:
  > No account or login needed. The game is played in landscape with one phone passed around a group. Tap "Setup Game" → "Start Game" to see a word round (the timer is random, 45–60 s). Tap "Popular Opinion" on the home screen for the second game mode. Haptics and sound are part of the gameplay.

**Version release:** "Manually release this version" lets you pick the moment (e.g. send friends the link right away).

## 7. Submit

- [ ] **Add for Review → Submit**. Review usually takes 1–3 days.
- [ ] If it's rejected, read Apple's message (often something small), fix it and resubmit. Claude can help.

## 8. Launch day

- [ ] Release → share the App Store link with friends while it's free.
- [ ] Add the $0.99 price change (step 6, Pricing) for the day you want it to switch.

---

### Optional: TestFlight for friends before launch
App Store Connect → TestFlight → add up to 10,000 external testers by email or with a public link.
The first external build needs a quick review (about 1 day). Builds expire after 90 days.

### Files in this folder
- `ios/GuessyGoRound.xcodeproj`: the Xcode project (generated from `ios/project.yml`)
- `ios/GuessyGoRound/`: the native shell (web view, haptics, offline bundle)
- `ios/AppStore/screenshots*`: App Store screenshots
- `ios/tools/`: scripts that regenerate the icon and screenshots
