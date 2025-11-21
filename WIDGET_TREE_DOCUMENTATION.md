# LinkCarge - UI Widget Trees (Textbasierte Skizzen)

Diese Dokumentation zeigt die Widget-Hierarchie für alle Haupt-Screens.

---

## 🏠 Home/Map Screen

```
Scaffold
├── Stack
│   ├── GoogleMap                             # Vollbild-Karte
│   │   ├── initialCameraPosition
│   │   ├── markers (Set<Marker>)            # Charger-Marker
│   │   └── myLocationEnabled: true
│   │
│   ├── SafeArea                              # Top UI
│   │   └── Column
│   │       ├── Card (Search Bar)
│   │       │   └── SearchField
│   │       │       ├── prefixIcon: Icons.search
│   │       │       └── onChanged: searchChargers()
│   │       │
│   │       └── SingleChildScrollView (horizontal)
│   │           └── Row (Filter Chips)
│   │               ├── FilterChip: "Price"
│   │               ├── FilterChip: "Distance"
│   │               ├── FilterChip: "Rating"
│   │               └── FilterChip: "Available Now"
│   │
│   └── DraggableScrollableSheet           # Bottom Chargers List
│       └── ListView.builder
│           └── ChargerCard (wiederholt)
│               ├── Image (Charger Photo)
│               ├── Title + Price
│               ├── Location + Distance
│               ├── Rating
│               └── onTap: → Detail Screen
│
└── FloatingActionButton (Column)
    ├── FAB: Toggle List/Map
    └── FAB: Create Listing (Red)
```

**UI Flow:**
1. User sieht Karte mit roten Markern
2. Suche/Filter in Top-Bar
3. Swipe-Up → Liste aller Chargers
4. Tap auf Marker/Card → Detail-Screen

---

## 📍 Charger Detail Screen

```
Scaffold
├── CustomScrollView
│   ├── SliverAppBar (expandedHeight: 300)
│   │   └── PageView (Charger Photos)
│   │       └── CachedNetworkImage (swipeable)
│   │
│   └── SliverToBoxAdapter
│       └── Column
│           ├── Padding (Header)
│           │   ├── Row
│           │   │   ├── Text: Title (displaySmall)
│           │   │   └── Icon: Verified Badge (if verified)
│           │   ├── Row: ⭐ Rating + Reviews
│           │   └── Row: 📍 Location
│           │
│           ├── Card (Host Info)
│           │   └── Row
│           │       ├── CircleAvatar (Host Photo)
│           │       ├── Column
│           │       │   ├── Text: "Hosted by {name}"
│           │       │   └── Text: "Tesla Owner"
│           │       └── IconButton: 💬 Message
│           │
│           ├── Padding (Description)
│           │   ├── Text: "About this charger"
│           │   └── Text: Description
│           │
│           ├── Card (Specifications)
│           │   └── Column
│           │       ├── Row: Type | Wall Connector
│           │       ├── Row: Max Power | 11 kW
│           │       ├── Row: Price | $0.35/kWh
│           │       └── Row: Status | Available (green)
│           │
│           ├── Wrap (Amenities)
│           │   └── Chip × n
│           │       ├── ✓ Covered Parking
│           │       ├── ✓ Security Camera
│           │       └── ...
│           │
│           ├── Card (Location)
│           │   ├── Row
│           │   │   ├── Text: "Location"
│           │   │   └── TextButton: "Get Directions"
│           │   └── GoogleMap (static preview, 200px)
│           │
│           └── Column (Reviews)
│               ├── Text: "Reviews"
│               └── Card × 3
│                   ├── Row
│                   │   ├── CircleAvatar
│                   │   └── Column
│                   │       ├── Text: Author Name
│                   │       └── Row: ⭐⭐⭐⭐⭐
│                   └── Text: Comment
│
└── BottomNavigationBar (Fixed)
    └── Container
        └── Row
            ├── Column (Price)
            │   ├── Text: "$0.35/kWh" (Red, Bold)
            │   └── Text: "per kWh"
            └── PrimaryButton: "Book Now" (Red)
```

**UI Flow:**
1. Hero-Image mit Swipe-Galerie
2. Scroll für alle Details
3. Tap "Book Now" → Booking Screen

---

## 📅 Booking Screen

```
Scaffold
├── AppBar
│   └── title: "Book Charger"
│
└── SingleChildScrollView
    └── Padding
        └── Column
            ├── Card (Charger Summary)
            │   └── Padding
            │       ├── Text: Title (titleLarge)
            │       ├── Row: 📍 Address
            │       └── Text: Price (Red)
            │
            ├── Text: "Select Dates" (titleLarge)
            ├── Card
            │   └── TableCalendar
            │       ├── rangeSelectionMode: true
            │       ├── selectedDecoration: Red Circle
            │       └── onRangeSelected: setDates()
            │
            ├── Text: "Select Times"
            ├── Row
            │   ├── Card (Start Time)
            │   │   └── InkWell
            │   │       ├── Icon: 🕐
            │   │       ├── Text: "Start Time"
            │   │       └── Text: "14:00"
            │   │
            │   └── Card (End Time)
            │       └── InkWell
            │           ├── Icon: 🕐
            │           ├── Text: "End Time"
            │           └── Text: "18:00"
            │
            ├── Card (Price Breakdown)
            │   └── Padding
            │       └── Column
            │           ├── Text: "Price Breakdown"
            │           ├── Row: Estimated Total | $45.00
            │           ├── Divider
            │           ├── Row: Platform Fee (15%) | $6.75
            │           ├── Divider
            │           └── Row: Total Amount | $51.75 (Red)
            │
            └── PrimaryButton: "Confirm Booking" (Red)
                └── onPressed: createBooking()
```

**UI Flow:**
1. Kalender: Range-Selection
2. Zeit-Picker: Start/End
3. Auto-Berechnung: Preis
4. Confirm → Stripe Payment → Success

---

## 👤 Profile Screen

```
Scaffold
├── AppBar
│   ├── title: "Profile"
│   └── actions
│       └── IconButton: ⚙️ Settings
│
└── SingleChildScrollView
    └── Column
        ├── SizedBox (height: 24)
        │
        ├── Column (Profile Header)
        │   ├── Stack
        │   │   ├── CircleAvatar (radius: 60)
        │   │   │   └── Image or Initials
        │   │   └── Positioned (bottom-right)
        │   │       └── Container: ✓ Verified Badge (Blue)
        │   ├── Text: Full Name (displaySmall)
        │   └── Text: Email (bodyMedium)
        │
        ├── Row (Stats Cards)
        │   ├── Card (Bookings)
        │   │   └── Column
        │   │       ├── Icon: 📅
        │   │       ├── Text: "12" (titleLarge)
        │   │       └── Text: "Bookings"
        │   ├── Card (Hostings)
        │   │   └── Column
        │   │       ├── Icon: 🏠
        │   │       ├── Text: "5"
        │   │       └── Text: "Hostings"
        │   └── Card (kWh Shared)
        │       └── Column
        │           ├── Icon: ⚡ (Green)
        │           ├── Text: "487"
        │           └── Text: "kWh Shared"
        │
        ├── Card (Verification Status)
        │   └── Padding
        │       └── Column
        │           ├── Row
        │           │   ├── Icon: 🛡️ (Blue)
        │           │   └── Text: "Verification"
        │           ├── Row: ✓ Email Verified
        │           ├── Row: ✓ Phone Verified
        │           ├── Row: ✓ ID Document
        │           └── Row: ✓ Tesla Vehicle
        │
        ├── Card (Tesla Vehicle)
        │   └── Padding
        │       └── Column
        │           ├── Row
        │           │   ├── Icon: 🚗 (Red)
        │           │   └── Text: "My Vehicle"
        │           ├── Text: "Model 3 Performance"
        │           ├── Text: "VIN: ...XYZ123"
        │           └── Row: 🔋 85% • 420 km range
        │
        ├── Card (Host Mode Toggle)
        │   └── Row
        │       ├── Icon: 🏠/👤
        │       ├── Column
        │       │   ├── Text: "Host Mode" / "Guest Mode"
        │       │   └── Text: Description
        │       └── Switch (Red when active)
        │
        └── Column (Action Buttons)
            ├── PrimaryButton: "Edit Profile"
            └── SecondaryButton: "Logout"
```

**UI Flow:**
1. Avatar + Stats Overview
2. Verification Checkboxes
3. Vehicle Info (from Tesla API)
4. Host/Guest Toggle
5. Edit/Logout Actions

---

## 🏗️ Create Listing Screen (Host)

```
Scaffold
├── AppBar
│   └── title: "Create Listing"
│
└── Form
    └── SingleChildScrollView
        └── Padding
            └── Column
                ├── Text: "List Your Charger" (displaySmall)
                ├── Text: Description
                │
                ├── Text: "Basic Information" (titleLarge)
                ├── CustomTextField
                │   ├── label: "Title"
                │   └── validator: required
                ├── CustomTextField
                │   ├── label: "Description"
                │   ├── maxLines: 4
                │   └── validator: required
                │
                ├── Text: "Location" (titleLarge)
                ├── CustomTextField
                │   ├── label: "Address"
                │   ├── prefixIcon: 📍
                │   └── validator: required
                │
                ├── Text: "Charger Details" (titleLarge)
                ├── DropdownButtonFormField
                │   ├── label: "Charger Type"
                │   └── items: [Wall Connector, Mobile, Universal, Other]
                ├── Text: "Max Power: 11 kW"
                ├── Slider
                │   ├── min: 3, max: 22
                │   ├── divisions: 19
                │   └── onChanged: setPower()
                ├── CustomTextField
                │   ├── label: "Price per kWh"
                │   └── keyboardType: number
                │
                ├── Text: "Amenities" (titleLarge)
                ├── Wrap (FilterChips)
                │   ├── FilterChip: Covered Parking
                │   ├── FilterChip: Security Camera
                │   ├── FilterChip: Well Lit
                │   ├── FilterChip: 24/7 Access
                │   └── FilterChip: WiFi Available
                │
                ├── Text: "Upload Photos" (titleLarge)
                ├── (if images.isEmpty)
                │   └── InkWell (Add Photo Button)
                │       ├── Icon: 📷 (40px)
                │       └── Text: "Add Photo"
                │   (else)
                │   └── ListView.horizontal
                │       ├── Image Thumbnail × n
                │       │   └── IconButton: ❌ Remove
                │       └── Add Photo Button
                │
                ├── Text: "Availability" (titleLarge)
                ├── Card
                │   └── TableCalendar
                │       ├── selectedDayPredicate: isSelected
                │       └── onDaySelected: toggleDate()
                │
                └── PrimaryButton: "Publish" (Red)
                    └── onPressed: submitListing()
```

**UI Flow:**
1. Multi-step Form mit Validation
2. Slider für Power-Auswahl
3. Image Picker: Gallery/Camera
4. Kalender: Multi-Select für Verfügbarkeit
5. Submit → API Call → Navigate Home

---

## 📋 Bookings Screen

```
Scaffold
├── AppBar
│   ├── title: "My Bookings"
│   └── TabBar
│       ├── Tab: "As Guest"
│       └── Tab: "As Host"
│
└── TabBarView
    ├── Tab 1: Guest Bookings
    │   └── ListView.builder
    │       └── Card (Booking)
    │           └── Padding
    │               └── Column
    │                   ├── Row
    │                   │   ├── Container (Status Badge)
    │                   │   │   ├── Icon: Status Icon
    │                   │   │   └── Text: "Confirmed" (Colored)
    │                   │   └── Text: "$45.00" (Red, Bold)
    │                   ├── Row: 📅 Date Range
    │                   ├── Row: ⚡ 45.5 kWh delivered
    │                   │
    │                   └── (if canBeCancelled)
    │                       └── Row
    │                           ├── OutlinedButton: "Cancel"
    │                           └── ElevatedButton: "View Details"
    │                     (if confirmed)
    │                       └── ElevatedButton: "Start Session"
    │                     (if inProgress)
    │                       └── ElevatedButton: "End Session" (Green)
    │
    └── Tab 2: Host Bookings
        └── (Gleiche Struktur wie Tab 1)
```

**UI Flow:**
1. Tabs: Guest vs Host
2. Cards mit Status-Badges (Farbcodiert)
3. Actions: Cancel, Start, End Session
4. Tap Card → Detail Modal (Bottom Sheet)

---

## 🌐 Community Screen

```
Scaffold
├── AppBar
│   ├── title: "Community"
│   └── TabBar
│       ├── Tab: "Feed"
│       └── Tab: "Achievements"
│
└── TabBarView
    ├── Tab 1: Feed
    │   └── RefreshIndicator
    │       └── ListView.builder
    │           └── Card (Post)
    │               └── Padding
    │                   └── Column
    │                       ├── Row (Author Header)
    │                       │   ├── CircleAvatar
    │                       │   ├── Column
    │                       │   │   ├── Row
    │                       │   │   │   ├── Text: Name
    │                       │   │   │   └── Icon: ✓ Verified
    │                       │   │   └── Text: Date
    │                       │   └── IconButton: ⋮ More
    │                       │
    │                       ├── (if achievement != null)
    │                       │   └── Container (Achievement Badge)
    │                       │       ├── Gradient Background
    │                       │       ├── Text: Emoji Icon (32px)
    │                       │       └── Column
    │                       │           ├── Text: "🎉 Achievement Unlocked!"
    │                       │           ├── Text: Name (Bold)
    │                       │           └── Text: Description
    │                       │
    │                       ├── Text: Content
    │                       ├── (if images.isNotEmpty)
    │                       │   └── ListView.horizontal (Images)
    │                       ├── Wrap (Tags)
    │                       │   └── Chip: #tag × n
    │                       │
    │                       └── Row (Actions)
    │                           ├── IconButton: ❤️ Like (Red if liked)
    │                           ├── Text: Like Count
    │                           ├── IconButton: 💬 Comment
    │                           ├── Text: Comment Count
    │                           └── IconButton: 📤 Share
    │
    └── Tab 2: Achievements
        └── GridView.builder (2 columns)
            └── Card (Achievement)
                └── Padding
                    └── Column
                        ├── Text: Emoji (48px)
                        ├── Text: Achievement Name
                        └── Container
                            └── Text: "{points} pts" (White on Red)
│
└── FloatingActionButton: ➕ Create Post (Red)
```

**UI Flow:**
1. Feed mit Posts (Instagram-Style)
2. Like/Comment Interactions
3. Achievement Badges hervorgehoben
4. Grid-View für alle Achievements
5. FAB: Create Post Dialog

---

## 🎨 Design System Zusammenfassung

### Spacing
```
Small: 4, 8px
Medium: 12, 16px
Large: 24, 32px
XLarge: 48, 64px
```

### Border Radius
```
Small: 8px (Inputs, Chips)
Medium: 12px (Cards)
Large: 20px (Bottom Sheets)
Circle: 50% (Avatars, Badges)
```

### Elevation/Shadows
```
Card: elevation 2
AppBar: elevation 0
FAB: elevation 6
Modal: elevation 8
```

### Typography Scale
```
displayLarge: 32px, Bold
displayMedium: 28px, Bold
displaySmall: 24px, SemiBold
titleLarge: 18px, SemiBold
bodyLarge: 16px, Regular
bodyMedium: 14px, Regular
```

---

**Diese Widget-Trees dienen als Blaupause für die Implementierung und Code-Reviews!**

