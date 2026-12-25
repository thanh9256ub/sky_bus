# Graph Report - skysoft_bus  (2026-12-25)

## Corpus Check
- 59 files · ~25,593 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 35 file(s) not represented in the graph (top: .xml 7, (none) 5, .plist 5)
- WARNING: 35 of 123 files seen (28%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 1534 nodes · 1784 edges · 53 communities (46 shown, 7 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS · INFERRED: 8 edges (avg confidence: 0.86)
- Token cost: 93,660 input · 0 output

## Graph Freshness
- Built from commit: `6cb08722`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- API Field Name Constants
- Permission & Feature Constants
- Map Marker Image Rendering
- Bus Line & Card Models
- Home Map Screen
- String & QR Utilities
- splash_screen.dart
- Pubspec Dependencies
- Ticket Data Model
- Ticket Detail & Payment
- Place Model
- Date Utilities
- Login Request Model
- Global State & Secure Storage
- Ticket Purchase Dialog
- iOS Runner (Swift)
- Profile & Navigation
- Login Screen
- Bus Card Screen
- Phone OTP Activation
- HTTP & Map Service
- setting_screen.dart
- Vehicle GPS Model
- main_screen.dart
- ticket_list_screen.dart
- Bus Line List Screen
- bus_loading.dart
- Bus API Service
- Location & Permissions
- Android NFC Activity
- API Response Types
- String Parsing Extensions
- Lint Configuration
- app_info_screen.dart
- State
- Admin Auth Service
- Graphify Workflow Docs
- _HomeScreenState
- sky_map_provider.dart
- place_marker_selector.dart
- package:material_ui/material_ui.dart
- place_marker_selector_test.dart
- Action Result Model
- page_router.dart
- Brand Logos
- Number Formatting
- Map Type Icons
- Double Formatting
- README

## God Nodes (most connected - your core abstractions)
1. `dependencies` - 25 edges
2. `ActionResult` - 11 edges
3. `_HomeScreenState` - 6 edges
4. `Graph-first codebase exploration rules` - 6 edges
5. `MainActivity` - 5 edges
6. `AppDelegate` - 5 edges
7. `BusLine` - 5 edges
8. `_BusLoadingState` - 4 edges
9. `HomeScreen` - 3 edges
10. `RunnerTests` - 3 edges

## Surprising Connections (you probably didn't know these)
- `Skysoft Diamond Icon (32x32)` --semantically_similar_to--> `Skysoft Technologies Company Logo (h80)`  [INFERRED] [semantically similar]
  assets/images/logo_32x32.png → assets/images/skysoft_logo_ok_h80.png
- `Default (Road) Map Type Icon` --semantically_similar_to--> `Hybrid (Satellite) Map Type Icon`  [INFERRED] [semantically similar]
  assets/images/default_mapicon.png → assets/images/hybrid_mapicon.png
- `BusCardResponse` --inherits--> `ActionResult`  [EXTRACTED]
  lib/models/bus_line_model.dart → lib/models/action_result.dart
- `BusLineResponse` --inherits--> `ActionResult`  [EXTRACTED]
  lib/models/bus_line_model.dart → lib/models/action_result.dart
- `ActiveResponse` --inherits--> `ActionResult`  [EXTRACTED]
  lib/models/login_model.dart → lib/models/action_result.dart

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Brand logo assets (Skysoft & SkyBus)** — assets_images_logo_32x32_image, assets_images_logo_skybus_image, assets_images_skysoft_logo_ok_h80_image [INFERRED 0.85]

## Communities (53 total, 7 thin omitted)

### Community 0 - "API Field Name Constants"
Cohesion: 0.01
Nodes (284): CAMERA_TAB, CUSTOMER_SERVICE_TAB, F_ACCOUNT_EXISTING, F_ACCOUNT_ID, F_ACTIVE_KEY, F_ALLOW_ACCESS_FROM, F_AMOUNT, F_APP_NAME (+276 more)

### Community 1 - "Permission & Feature Constants"
Cohesion: 0.01
Nodes (204): APPROVE_LOGIN_DEVICE, DELETE, EXECUTE, HIDDEN_BLUETOOTH_DOWNLOAD, HIDDEN_CHANGE_CARD_NO, HIDDEN_CHANGE_DRIVER_MULTI, HIDDEN_CHANGE_DRIVER_SINGLE, HIDDEN_CHANGE_SIM_NO (+196 more)

### Community 2 - "Map Marker Image Rendering"
Cohesion: 0.02
Nodes (73): anchor, box, bytes, c, _cache, CachedPlaceIcon, CachedVehiclePlate, canvas (+65 more)

### Community 3 - "Bus Line & Card Models"
Cohesion: 0.02
Nodes (86): amount, avatar, avatarDate, avatarMd5, balanceAmount, busLines, cardNo, checked (+78 more)

### Community 4 - "Home Map Screen"
Cohesion: 0.03
Nodes (54): addTileOverlay, _allMarkers, build, buildListItem, _buildPlaceMarker, busLines, clearSelectedBusLine, createState (+46 more)

### Community 5 - "String & QR Utilities"
Cohesion: 0.04
Nodes (46): 0, amountQRString, bankAccountBuilder, builder, bytes, CHARFORM_NOHORN, CHARFORM_UNICODE, convert (+38 more)

### Community 6 - "splash_screen.dart"
Cohesion: 0.08
Nodes (20): build, _connectivity, _connSub, createState, deviceInfoPlugin, dispose, _handleConnectionError, hasError (+12 more)

### Community 7 - "Pubspec Dependencies"
Cohesion: 0.05
Nodes (39): dependencies, connectivity_plus, crypto, cupertino_icons, device_info_plus, firebase_auth, firebase_core, flutter (+31 more)

### Community 8 - "Ticket Data Model"
Cohesion: 0.06
Nodes (30): accountID, bankAccountNo, bankID, createDate, customerID, fromJson, fromPlaceID, fromPlaceName (+22 more)

### Community 9 - "Ticket Detail & Payment"
Cohesion: 0.07
Nodes (23): Ticket, build, createState, pushToHomeScreen, screenshotController, ticket, build, createState (+15 more)

### Community 10 - "Place Model"
Cohesion: 0.07
Nodes (28): createDate, description, direction, englishName, fromJson, fromValue, granted, groupID (+20 more)

### Community 11 - "Date Utilities"
Cohesion: 0.10
Nodes (24): convertToInternationalPhoneNumber, DateOnlyCompare, defaultCountryCode, EndOfDay, FirstDayOfMonth, FormatDate, FormatDateTime, FormatDateTimeCompact (+16 more)

### Community 12 - "Login Request Model"
Cohesion: 0.08
Nodes (25): accountExisting, accountID, activeKey, appName, appOS, appVersion, authenByFirebase, authenKey (+17 more)

### Community 13 - "Global State & Secure Storage"
Cohesion: 0.08
Nodes (19): LoginRequest, SignupRequest, baseUrl, downloadQrCode, LIGHT_GREY, loginRequest, loginResponse, moneyFormat (+11 more)

### Community 14 - "Ticket Purchase Dialog"
Cohesion: 0.09
Nodes (20): Matrix, Place, TicketAddRequest, addNewTicket, build, confirmBtn, createState, dispose (+12 more)

### Community 15 - "iOS Runner (Swift)"
Cohesion: 0.10
Nodes (8): FirebaseCore, Flutter, GoogleMaps, AppDelegate, SceneDelegate, RunnerTests, UIKit, XCTest

### Community 16 - "Profile & Navigation"
Cohesion: 0.11
Nodes (12): openBusLineListScreen, build, createState, isLoggedIn, profileFeature, ProfileScreen, _ProfileScreenState, pushToAppInfoScreen (+4 more)

### Community 17 - "Login Screen"
Cohesion: 0.10
Nodes (14): build, _buildSubmitButton, createState, _fieldDecoration, formLogin, isLoading, _key, LoginScreen (+6 more)

### Community 18 - "Bus Card Screen"
Cohesion: 0.11
Nodes (15): BusCard, build, buildCardInfoSection, buildTicketCard, busCard, cardNo, cardNoController, copyCardNo (+7 more)

### Community 19 - "Phone OTP Activation"
Cohesion: 0.10
Nodes (17): ActiveRequest, activatePassenger, build, ConfirmPhoneLogin, _ConfirmPhoneLoginState, createState, defaultPinTheme, focusedPinTheme (+9 more)

### Community 20 - "HTTP & Map Service"
Cohesion: 0.12
Nodes (10): clearSession, cookies, _decoder, _encoder, _generateCookieHeader, headers, HttpService, post (+2 more)

### Community 21 - "setting_screen.dart"
Cohesion: 0.14
Nodes (11): build, createState, darkModeEnabled, logout, notificationsEnabled, sectionTitle, settingsGroup, SettingsScreen (+3 more)

### Community 22 - "Vehicle GPS Model"
Cohesion: 0.11
Nodes (16): currentSpeed, customerID, direction, engineState, fromJson, gpsDate, gpsState, phoneNo (+8 more)

### Community 23 - "main_screen.dart"
Cohesion: 0.10
Nodes (14): build, changePage, connection, _connectivity, _connectivitySub, createState, dispose, handleConnect (+6 more)

### Community 24 - "ticket_list_screen.dart"
Cohesion: 0.12
Nodes (14): build, createState, dispose, filteredTickets, getListTicket, initState, isLoading, listTickets (+6 more)

### Community 25 - "Bus Line List Screen"
Cohesion: 0.12
Nodes (13): BusLine, build, BusLineListScreen, _BusLineListScreenState, busLines, createState, dispose, filteredBusLines (+5 more)

### Community 26 - "bus_loading.dart"
Cohesion: 0.08
Nodes (21): _bodyHeight, build, _busDark, _busLight, BusLoading, _BusLoadingState, _BusPainter, _busWidth (+13 more)

### Community 27 - "Bus API Service"
Cohesion: 0.17
Nodes (7): addNewTicket, BusService, getCard, listBusLines, listTickets, searchNearVehicles, updateStarMark

### Community 28 - "Location & Permissions"
Cohesion: 0.17
Nodes (7): calculateDistance, _checkPermission, currentLocation, _executePermissionCheck, getCurrentLocation, MapHelper, _permissionRequestFuture

### Community 30 - "API Response Types"
Cohesion: 0.18
Nodes (11): ActionResult, BusCardResponse, BusLineResponse, ActiveResponse, LoginResponse, SignupResponse, PlaceGroupResponse, PlaceResponse (+3 more)

### Community 31 - "String Parsing Extensions"
Cohesion: 0.18
Nodes (10): KeepDigitsLetters, KeepLetters, KeepOnlyDigits, ParseDate, ParseDateTime, ParseInt, ParseTZ, RemoveAccentsOnString (+2 more)

### Community 32 - "Lint Configuration"
Cohesion: 0.22
Nodes (8): analyzer, errors, exclude, constant_identifier_names, non_constant_identifier_names, include, linter, rules

### Community 33 - "app_info_screen.dart"
Cohesion: 0.05
Nodes (30): MyApp, MapLayerType, icon, label, module, page, TabItem, AppInfoScreen (+22 more)

### Community 34 - "State"
Cohesion: 0.23
Nodes (10): TicketPaymentScreen, _TicketPaymentScreenState, CardScreen, _CardScreenState, DetailTicketScreen, _DetailTicketScreenState, TicketListScreen, _TicketListScreenState (+2 more)

### Community 35 - "Admin Auth Service"
Cohesion: 0.25
Nodes (5): activatePassenger, AdminService, login, reactivePassenger, signup

### Community 36 - "Graphify Workflow Docs"
Cohesion: 0.38
Nodes (6): graphify-out/graph.json, graphify-out/GRAPH_REPORT.md, graphify (knowledge graph tooling), graphify CLI lookup commands (def, callers, callees, chain, importers, tests, outline, query, path, explain, section), graphify update . (AST-only incremental update), graphify-out/wiki/index.md

### Community 38 - "sky_map_provider.dart"
Cohesion: 0.18
Nodes (5): getAddress, MapService, baseUrl, getTile, SkyMapTileProvider

### Community 39 - "place_marker_selector.dart"
Cohesion: 0.08
Nodes (20): area, center, _centerOf, dLat, dLng, _expand, items, kMaxPlaceLabels (+12 more)

### Community 40 - "package:material_ui/material_ui.dart"
Cohesion: 0.12
Nodes (9): build, initializeApp, main, build, infoTile, name, phoneNumber, build (+1 more)

### Community 41 - "place_marker_selector_test.dart"
Cohesion: 0.22
Nodes (4): _line, main, region, select

### Community 42 - "Action Result Model"
Cohesion: 0.33
Nodes (3): errorCode, errorMessage, fromJson

### Community 44 - "Brand Logos"
Cohesion: 0.50
Nodes (5): Skysoft Diamond Icon (32x32), SkyBus App Logo (map pin + bus wordmark), SkyBus Product Brand, Skysoft Technologies Company Logo (h80), Skysoft Technologies Brand

### Community 45 - "Number Formatting"
Cohesion: 0.40
Nodes (4): TextTimeOnInt, Format, FormatCurrency, FormatThousand

### Community 47 - "Map Type Icons"
Cohesion: 0.50
Nodes (4): Default (Road) Map Type Icon, Normal/Road Map Layer, Hybrid/Satellite Map Layer, Hybrid (Satellite) Map Type Icon

### Community 48 - "Double Formatting"
Cohesion: 0.50
Nodes (3): DoubleExtension, FormatDistance, FormatDouble

### Community 50 - "README"
Cohesion: 0.67
Nodes (3): Flutter online documentation (docs.flutter.dev), Getting Started, skysoft_bus Flutter project

## Knowledge Gaps
- **1135 isolated node(s):** `wantKeepAlive`, `skyMapTileProvider`, `_maptype`, `currentLocation`, `currentZoom` (+1130 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 1285 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **7 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `BusLine` connect `Bus Line List Screen` to `Bus Line & Card Models`, `Home Map Screen`, `Ticket Purchase Dialog`, `place_marker_selector.dart`?**
  _High betweenness centrality (0.006) - this node is a cross-community bridge._
- **What connects `wantKeepAlive`, `skyMapTileProvider`, `_maptype` to the rest of the system?**
  _1135 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `API Field Name Constants` be split into smaller, more focused modules?**
  _Cohesion score 0.007017543859649123 - nodes in this community are weakly interconnected._
- **Why does `Place` connect `Ticket Purchase Dialog` to `Bus Line & Card Models`, `place_marker_selector.dart`?**
  _High betweenness centrality (0.002) - this node is a cross-community bridge._
- **Should `Permission & Feature Constants` be split into smaller, more focused modules?**
  _Cohesion score 0.00966183574879227 - nodes in this community are weakly interconnected._
- **Why does `BusCard` connect `Bus Card Screen` to `Bus Line & Card Models`?**
  _High betweenness centrality (0.001) - this node is a cross-community bridge._
- **Should `Map Marker Image Rendering` be split into smaller, more focused modules?**
  _Cohesion score 0.021505376344086023 - nodes in this community are weakly interconnected._