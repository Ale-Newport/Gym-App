# App Store submission sheet

Everything App Store Connect asks for, ready to paste. English is the primary language; Spanish is
provided as a full localisation. The other eight languages the app ships in can fall back to English
metadata, or be added later — the screenshots already exist for all ten.

---

## 1. Build

| Field | Value |
|---|---|
| Bundle ID | `com.alejandronewport.forge` (widget: `com.alejandronewport.forge.widgets`) |
| App Group | `group.com.alejandronewport.forge` |
| Team | `SM3MGV3PY8` |
| Version / build | `1.0.0` (`1`) — `MARKETING_VERSION` / `CURRENT_PROJECT_VERSION` in `project.yml` |
| Archive | Xcode → Window → Organizer → *Forge 1.0.0 (1)* |
| Devices | iPhone and iPad, iOS 18.0 or later |
| Encryption | `ITSAppUsesNonExemptEncryption = false` — no export-compliance questions |

To upload from the command line: `Tools/archive.sh --upload` (archives the Release build, signs it
for the App Store and uploads it; the build number is the date and time, so every upload is new).
`Tools/archive.sh` alone stops at `build/export/Forge.ipa`. From Xcode: Organizer → select the
archive → **Distribute App** → **App Store Connect** → **Upload** (bump `CURRENT_PROJECT_VERSION`
first).

## 2. App information

| Field | Value |
|---|---|
| Name (EN) | Forge: Workout & Nutrition |
| Name (ES) | Forge: Entreno y Nutrición |
| Subtitle (EN) | Adaptive gym plans and macros |
| Subtitle (ES) | Rutinas y macros adaptativos |
| Primary category | Health & Fitness |
| Secondary category | Food & Drink |
| SKU | `forge-ios-1` (any unique string; never shown) |
| Content rights | Contains third-party content, with the rights to use it: the exercise dataset (MIT), USDA FoodData Central (public domain) and Open Food Facts (ODbL), all credited in Settings → Legal |
| Copyright | 2026 Alejandro Newport Diaz |

The name must be unique on the App Store. If App Store Connect rejects one, the home-screen name stays
"Forge" whatever the listing is called.

## 3. Version information

### Promotional text

**EN** — Your plan adapts after every session: load, reps and calories follow what you actually did,
and every change tells you why. No account, no ads, works offline.

**ES** — Tu plan se adapta tras cada sesión: carga, repeticiones y calorías siguen lo que de verdad
hiciste, y cada cambio te dice por qué. Sin cuenta, sin anuncios, sin conexión.

### Keywords

**EN** — `training,planner,strength,progressive overload,hypertrophy,calorie,food log,barcode,deload,tdee`

**ES** — `gimnasio,pesas,fuerza,hipertrofia,sobrecarga progresiva,calorías,dieta,código de barras,entrenador`

Words already in the name and subtitle are left out: the App Store indexes those anyway.

### Description (EN)

```
Forge plans your training and nutrition, then adjusts both to what you actually do.

A PLAN BUILT FOR YOU
Tell Forge your goal, experience, schedule and equipment. It picks a split, sets weekly volume for every muscle group and fills each session with exercises chosen for you.

500 EXERCISES, EACH ANIMATED
Every exercise comes with an original 3D animation of the same athlete, so you always see the movement clearly, plus step-by-step instructions in ten languages.

PROGRESSION THAT EXPLAINS ITSELF
After each session Forge decides, exercise by exercise, whether to add weight, add reps, hold or back off — and tells you why: "Increased your bench press from 60 to 62.5 kg because you completed 3×12 twice with reps in reserve." When the pattern says you need a lighter week, it suggests a deload. It never imposes one.

SWAP ANY EXERCISE
Machine taken? Only dumbbells? Want something easier? Ask for an alternative and Forge ranks the fairest swaps by muscle, movement and equipment.

NUTRITION THAT FITS THE PLAN
Calorie and macro targets come from your profile and goal. Log food from a built-in database that works offline, scan a barcode, or add your own foods, meals and recipes.

YOU STAY IN CHARGE
Override any recommendation, lock any exercise, or build a program from scratch. Track history, personal records and body weight, and keep your next workout and today's macros on a widget.

FORGE PRO (OPTIONAL)
Everything above is free. Forge Pro adds strength trends, weekly volume per muscle, adherence and nutrition progress; a library of programmes with templates, cloning and versions; and a nutrition coach that adjusts calories from your weight trend and suggests meals that fit your day. Weekly or monthly subscription, both starting with a one-week free trial for new subscribers; the price is shown before you confirm.

PRIVATE BY DESIGN
No account, no ads, no tracking. Your data stays on your device. Anonymous usage statistics and crash reports are off unless you turn them on. Apple Health is optional, and you can export or back up everything at any time.

Payment is charged to your Apple Account at confirmation. Subscriptions renew automatically unless cancelled at least 24 hours before the end of the current period; manage or cancel them in your Apple Account settings.
Terms of Use: https://ale-newport.github.io/Gym-App/terms/
Privacy Policy: https://ale-newport.github.io/Gym-App/privacy/

Forge gives fitness and nutrition estimates for healthy adults. It is not medical advice.
```

### Description (ES)

```
Forge planifica tu entrenamiento y tu nutrición, y ajusta ambos a lo que de verdad haces.

UN PLAN HECHO PARA TI
Cuéntale a Forge tu objetivo, tu experiencia, tu horario y tu material. Elige una división, fija el volumen semanal de cada grupo muscular y llena cada sesión con ejercicios escogidos para ti.

500 EJERCICIOS, TODOS ANIMADOS
Cada ejercicio tiene una animación 3D original del mismo atleta, para que siempre veas el movimiento con claridad, e instrucciones paso a paso en diez idiomas.

UNA PROGRESIÓN QUE SE EXPLICA
Tras cada sesión, Forge decide ejercicio a ejercicio si subir peso, sumar repeticiones, mantener o aflojar, y te dice por qué: «He subido tu press de banca de 60 a 62,5 kg porque completaste 3×12 dos veces con repeticiones en reserva». Cuando ve que necesitas una semana más ligera, te propone una descarga. Nunca te la impone.

CAMBIA CUALQUIER EJERCICIO
¿La máquina está ocupada? ¿Solo tienes mancuernas? ¿Quieres algo más fácil? Pide una alternativa y Forge ordena los cambios más justos por músculo, movimiento y material.

UNA NUTRICIÓN A LA MEDIDA DEL PLAN
Los objetivos de calorías y macros salen de tu perfil y tu meta. Registra comida desde una base de datos integrada que funciona sin conexión, escanea un código de barras o añade tus propios alimentos, comidas y recetas.

TÚ TIENES EL CONTROL
Cambia cualquier recomendación, bloquea cualquier ejercicio o crea un programa desde cero. Sigue tu historial, tus récords personales y tu peso, y ten tu próximo entreno y los macros del día en un widget.

FORGE PRO (OPCIONAL)
Todo lo anterior es gratis. Forge Pro añade tendencias de fuerza, volumen semanal por músculo, adherencia y progreso de nutrición; una biblioteca de programas con plantillas, duplicados y versiones; y un coach de nutrición que ajusta las calorías según la tendencia de tu peso y te sugiere comidas que encajan en tu día. Suscripción semanal o mensual, ambas con una semana de prueba gratuita para nuevos suscriptores; el precio se muestra antes de confirmar.

PRIVADA DE SERIE
Sin cuenta, sin anuncios, sin rastreo. Tus datos se quedan en tu dispositivo. Las estadísticas de uso anónimas y los informes de fallos están desactivados salvo que los actives. Salud de Apple es opcional, y puedes exportar o hacer copia de todo cuando quieras.

El pago se carga en tu cuenta de Apple al confirmar. Las suscripciones se renuevan automáticamente salvo que se cancelen al menos 24 horas antes del final del periodo actual; gestiónalas o cancélalas en los ajustes de tu cuenta de Apple.
Condiciones de uso: https://ale-newport.github.io/Gym-App/es/terms/
Política de privacidad: https://ale-newport.github.io/Gym-App/es/privacy/

Forge ofrece estimaciones de forma física y nutrición para adultos sanos. No es consejo médico.
```

### URLs

| Field | Value |
|---|---|
| Support URL | `https://ale-newport.github.io/Gym-App/support/` (ES: `/es/support/`) |
| Privacy Policy URL | `https://ale-newport.github.io/Gym-App/privacy/` (ES: `/es/privacy/`) |
| Marketing URL | `https://ale-newport.github.io/Gym-App/` |
| Terms of Use (EULA) | Use Apple's standard EULA in App Store Connect and keep the Terms of Use link in the description (above), as App Review requires for auto-renewable subscriptions. Page: `https://ale-newport.github.io/Gym-App/terms/` |

All pages are built from `site/` and deployed by `.github/workflows/pages.yml` (see [WEBSITE.md](WEBSITE.md)).

### Screenshots

Upload from `Screenshots/`, generated by `Tools/screenshots.sh --all-languages`:

| App Store Connect slot | Folder | Size |
|---|---|---|
| iPhone 6.9" Display | `Screenshots/iphone-6.9/<language>/` | 1320 × 2868 |
| iPad 13" Display | `Screenshots/ipad-13/<language>/` | 2064 × 2752 |

Eight per set, in order: Home, today's workout, active session, exercise library, exercise detail,
food log, Progress, Settings. Languages: `en es it tr ru zh-Hans hi pl ko fr`.

## 4. App Privacy

The questionnaire must declare data that **can** be collected, even though both services are opt-in.
Mirror `GymApp/App/PrivacyInfo.xcprivacy`:

| Data type | Collected | Linked to the user | Used for tracking | Purposes |
|---|---|---|---|---|
| Usage Data › Product Interaction | Yes (only with *Share usage statistics* on) | No | No | Analytics |
| Identifiers › Device ID (random analytics install ID, not IDFA/IDFV) | Yes (same switch) | No | No | Analytics |
| Diagnostics › Crash Data | Yes (only with *Send crash reports* on) | No | No | App Functionality |
| Diagnostics › Performance Data | Yes (same switch) | No | No | App Functionality |
| Diagnostics › Other Diagnostic Data | Yes (same switch) | No | No | App Functionality |

Everything else: not collected. Health & Fitness, body measurements and food logs stay on device;
Open Food Facts lookups carry only the search term or barcode and no identifier; purchases are
Apple's. Details: [PRIVACY.md](PRIVACY.md) and [ANALYTICS.md](ANALYTICS.md). If a build ships
without telemetry keys, the honest answer becomes **Data Not Collected**.

## 5. Age rating

Answer **None / No** to every content question (violence, sexual content, profanity, gambling,
horror, alcohol or drugs, user-generated content, unrestricted web access, messaging). For medical
or treatment information, answer **No**: the app gives general fitness and nutrition estimates, not
diagnosis or treatment. Expected rating: **4+**.

## 6. App Review information

| Field | Value |
|---|---|
| Sign-in required | No — there is no account of any kind |
| Contact | Your name, phone and email |

**Notes for the reviewer:**

```
Forge needs no account and works fully offline. On first launch a five-screen setup (about you, goal, week, equipment, reminders) builds a training program, followed by a short guide to the five tabs; every screen is reachable afterwards from the tab bar, and the guide can be replayed from Settings → About.

- Apple Health is optional and off until the user enables it in Settings → Health. The app reads body mass, height, workouts, active energy, steps and sleep, and writes only completed workouts and body-mass entries.
- The camera is used only to scan food barcodes (Nutrition → add food → scan). Barcode and search lookups go to Open Food Facts; nothing else contacts a server.
- Notifications are local. The setup asks on the app's own screen first and only shows the iOS permission prompt if the user turns a reminder on; "Not now" never asks. Nothing is scheduled without both yes answers.
- Calorie, macro and training figures are estimates for healthy adults, not medical advice; the app says so next to its energy targets and in Settings → Legal.
- Exercise illustrations are original 3D renders made for this app.
- Forge Pro (auto-renewable, monthly and weekly, one subscription group, each with a one-week free trial) unlocks Progress → Strength/Volume/Adherence/Nutrition, Program → versions/templates/clone, and Nutrition → meal suggestions and target proposals. The paywall opens from any locked item or Settings → Forge Pro → See plans; it has Restore purchases, Terms of Use and Privacy Policy links and a close button. Purchases are verified on device with StoreKit 2; no server or account is involved. Settings → Forge Pro also offers manage/cancel, refund request and offer-code redemption through Apple's sheets.
- Usage statistics (PostHog) and crash reports (Sentry) are opt-in, off by default, and never include health, body, food or training data.
```

## 7. In-app purchases

| Field | Monthly | Weekly |
|---|---|---|
| Type | Auto-renewable subscription | Auto-renewable subscription |
| Product ID | `com.alejandronewport.forge.pro.monthly` | `com.alejandronewport.forge.pro.weekly` |
| Subscription group | *Forge Pro* (both in the same group; monthly is level 1, weekly level 2) | |
| Duration | 1 month | 1 week |
| Price | **Owner's decision** (local test config: 6.99) | **Owner's decision** (local test config: 2.49) |
| Introductory offer | Free trial, **1 week**, new subscribers, all territories | Free trial, **1 week**, new subscribers, all territories |
| Display name (EN / ES) | Forge Pro Monthly / Forge Pro mensual | Forge Pro Weekly / Forge Pro semanal |
| Description (EN) | Insights, programme library and nutrition coach, billed monthly. | Insights, programme library and nutrition coach, billed weekly. |
| Description (ES) | Estadísticas, biblioteca de programas y coach de nutrición, cobro mensual. | Estadísticas, biblioteca de programas y coach de nutrición, cobro semanal. |
| Review screenshot | The paywall (`PaywallView`) on iPhone | same |

The product IDs are fixed in `GymApp/Core/Store/AppConfig.swift`; prices and trials come from App
Store Connect at runtime and are never hard-coded. `StoreKit/Forge.storekit` holds **test prices
only** for local runs. Enable **App Store Server Notifications** only if a server is ever added;
Forge has none. See [SUBSCRIPTIONS.md](SUBSCRIPTIONS.md).

## 8. Steps to publish

Everything below needs your Apple account, money or a public decision, so it is yours to do.
The complete, ordered checklist — including TestFlight — is [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md).

1. **Website.** Switch Settings → Pages → Source to *GitHub Actions* so `pages.yml` deploys `site/`.
2. **Create the app record** in [App Store Connect](https://appstoreconnect.apple.com): iOS, English
   (primary) and Spanish, name *Forge: Workout & Nutrition*, bundle ID `com.alejandronewport.forge`,
   SKU `forge-ios-1`.
3. **Create the subscription group and products** (section 7), set prices and the trial, and
   accept the Paid Applications agreement (banking and tax) — required before subscriptions work
   even in TestFlight.
4. **Archive and upload** (section 1), then test in TestFlight with a Sandbox account.
5. **Fill the listing** from sections 2–7 and upload screenshots from `Screenshots/`.
6. **Submit for review** with the first subscription attached to the version — only when you decide
   to publish.

Before uploading, on a real iPhone (the Simulator cannot do these):

- [ ] Finish setup, tap *Turn on reminders* and accept; check Settings → Notifications shows it on.
- [ ] Finish setup on a second install with *Not now*; check iOS never showed a permission prompt.
- [ ] Start a workout, complete a set with the app in the background, and let the rest timer end.
- [ ] Scan a real barcode; grant and then deny Health.
- [ ] Buy, cancel, and restore Forge Pro with a Sandbox account; check Pro locks again on expiry.

For every later build, raise `CURRENT_PROJECT_VERSION` in `project.yml`, run `Tools/regen.sh`, and
archive again.
